if bootstrap = System.get_env("MIX_WORKSPACE_OPS_BOOTSTRAP"), do: Code.require_file(bootstrap)

defmodule MixTaskChat.MixProject do
  use Mix.Project

  def project do
    [
      app: :mix_task_chat,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      # Reference the SDK from parent directory
      claude_agent_sdk_dep()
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
