if bootstrap = System.get_env("MIX_WORKSPACE_OPS_BOOTSTRAP"), do: Code.require_file(bootstrap)

defmodule DocumentGeneration.MixProject do
  use Mix.Project

  def project do
    [
      app: :document_generation,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      dialyzer: dialyzer()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      # Excel generation
      {:elixlsx, "~> 0.6.0"},

      # Claude Agent SDK from parent directory
      claude_agent_sdk_dep(),

      # Development and testing
      {:dialyxir, "~> 1.4.9", only: [:dev], runtime: false},
      {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false}
    ]
  end

  defp dialyzer do
    [
      plt_file: {:no_warn, "priv/plts/dialyzer.plt"},
      plt_add_apps: [:mix]
    ]
  end

  defp claude_agent_sdk_dep do
    workspace_dep({:claude_agent_sdk, "~> 0.21.4"})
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
