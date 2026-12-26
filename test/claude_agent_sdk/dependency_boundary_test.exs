defmodule ClaudeAgentSDK.DependencyBoundaryTest do
  use ExUnit.Case, async: true

  @repo_root Path.expand("../..", __DIR__)

  @forbidden_deps [
    :agent_session_manager,
    :grok_cli_sdk,
    :gemini_cli_sdk,
    :codex_sdk,
    :amp_sdk,
    :inference
  ]

  test "claude_agent_sdk does not declare ASM or sibling SDK deps" do
    assert_forbidden_deps_absent(Mix.Project.config()[:deps], @forbidden_deps)
  end

  test "release metadata targets 0.22.0 and requires Elixir 1.19" do
    project = Mix.Project.config()

    assert project[:version] == "0.22.0"
    assert project[:elixir] == "~> 1.19"
  end

  test "publish mode requires Core 0.13.0 from Hex" do
    code = """
    Mix.start()
    Mix.Project.in_project(:claude_agent_sdk, ".", fn _ ->
      {:cli_subprocess_core, "~> 0.13.0"} =
        List.keyfind(Mix.Project.config()[:deps], :cli_subprocess_core, 0)
    end)
    """

    for task <- ["hex.build", "hex.publish"] do
      assert {_, 0} = System.cmd("elixir", ["-e", code, task], cd: @repo_root)
    end
  end

  test "public SDK source does not expose raw Execution Plane structs" do
    violations =
      @repo_root
      |> Path.join("lib/**/*.ex")
      |> Path.wildcard()
      |> Enum.filter(fn path ->
        path
        |> File.read!()
        |> String.contains?("ExecutionPlane.")
      end)
      |> Enum.map(&Path.relative_to(&1, @repo_root))

    assert violations == []
  end

  defp assert_forbidden_deps_absent(deps, forbidden_deps) when is_list(deps) do
    declared = MapSet.new(Enum.map(deps, &dep_name/1))

    Enum.each(forbidden_deps, fn dep ->
      refute MapSet.member?(declared, dep),
             "claude_agent_sdk must not declare dependency on #{inspect(dep)}"
    end)
  end

  defp dep_name({name, _requirement}), do: name
  defp dep_name({name, _requirement, _opts}), do: name
end
