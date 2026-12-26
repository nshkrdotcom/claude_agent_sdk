if bootstrap = System.get_env("MIX_WORKSPACE_OPS_BOOTSTRAP"), do: Code.require_file(bootstrap)

defmodule SkillInvocation.MixProject do
  use Mix.Project

  def project do
    [
      app: :skill_invocation,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      dialyzer: [
        plt_add_apps: [:jason, :claude_agent_sdk]
      ]
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      claude_agent_sdk_dep(),
      {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4.9", only: [:dev, :test], runtime: false}
    ]
  end

  defp claude_agent_sdk_dep do
    workspace_dep({:claude_agent_sdk, "~> 0.22.0"})
  end

  defp workspace_dep(committed) do
    cond do
      function_exported?(MixWorkspaceOpsBootstrap, :dep, 2) ->
        apply(MixWorkspaceOpsBootstrap, :dep, [committed, __DIR__])

      File.exists?(Path.expand("../../mix.exs", __DIR__)) ->
        {:claude_agent_sdk, path: "../.."}

      true ->
        committed
    end
  end
end
