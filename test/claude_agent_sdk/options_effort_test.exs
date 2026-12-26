defmodule ClaudeAgentSDK.Options.EffortTest do
  use ClaudeAgentSDK.SupertesterCase

  import ExUnit.CaptureLog

  alias ClaudeAgentSDK.Config.Env
  alias ClaudeAgentSDK.{Options, TestEnvHelpers}

  defp new_options(opts) do
    Options.new(Keyword.merge([model: "sonnet", provider_backend: :anthropic], opts))
  end

  describe "effort option" do
    test "strict Claude 5.6 selections preserve the model and each effort in CLI arguments" do
      for id <- ~w(claude-opus-5-6 claude-sonnet-5-6),
          effort <- [:low, :medium, :high, :xhigh, :max] do
        opts = new_options(model: id, effort: effort, allow_unknown_model: false)
        pairs = Enum.chunk_every(Options.to_args(opts), 2, 1, :discard)
        assert ["--model", id] in pairs
        assert ["--effort", Atom.to_string(effort)] in pairs
      end
    end

    test "defaults to nil" do
      opts = new_options([])
      assert opts.effort == nil
    end

    test "accepts :low" do
      opts = new_options(effort: :low)
      assert opts.effort == :low
    end

    test "accepts :medium" do
      opts = new_options(effort: :medium)
      assert opts.effort == :medium
    end

    test "accepts :high" do
      opts = new_options(effort: :high)
      assert opts.effort == :high
    end

    test "accepts :xhigh" do
      opts = new_options(effort: :xhigh)
      assert opts.effort == :xhigh
    end

    test "emits --effort flag when set" do
      opts = new_options(effort: :high)
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "high"
    end

    test "does not emit --effort when nil" do
      opts = new_options(effort: nil)
      args = Options.to_args(opts)
      refute "--effort" in args
    end

    test "accepts :max" do
      opts = new_options(effort: :max)
      assert opts.effort == :max
    end

    test "emits --effort max" do
      opts = new_options(effort: :max, model: "opus")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "max"
    end

    test "rejects invalid effort at construction time" do
      error = assert_raise ArgumentError, fn -> Options.new(effort: :turbo) end

      assert Exception.message(error) =~ "effort must be one of"
    end

    test "rejects invalid effort when converting a struct literal to args" do
      error =
        assert_raise ArgumentError, fn ->
          %Options{effort: :turbo}
          |> Options.to_args()
        end

      assert Exception.message(error) =~ "effort must be one of"
    end
  end

  describe "effort + haiku gating" do
    test "forwards effort for the Haiku alias and current pinned model" do
      for model <- ["haiku", "claude-haiku-5-5"] do
        opts = new_options(effort: :xhigh, model: model)
        assert ["--effort", "xhigh"] in Enum.chunk_every(Options.to_args(opts), 2, 1, :discard)
      end
    end

    test "strips effort on pinned legacy Haiku" do
      opts = new_options(effort: :medium, model: "claude-haiku-4-5-20251001")

      log =
        capture_log(fn ->
          args = Options.to_args(opts)
          refute "--effort" in args
        end)

      assert log =~ "is not supported for model claude-haiku-4-5-20251001"
    end

    test "respects SDK log_level filter when warning is emitted" do
      previous_level = Application.get_env(:claude_agent_sdk, :log_level, :warning)
      Application.put_env(:claude_agent_sdk, :log_level, :off)

      on_exit(fn ->
        Application.put_env(:claude_agent_sdk, :log_level, previous_level)
      end)

      opts = new_options(effort: :high, model: "claude-haiku-4-5")

      log =
        capture_log(fn ->
          args = Options.to_args(opts)
          refute "--effort" in args
        end)

      assert log == ""
    end

    test "allows effort on opus" do
      opts = new_options(effort: :high, model: "opus")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :max effort on opus" do
      opts = new_options(effort: :max, model: "opus")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "max"
    end

    test "allows :xhigh effort on opus" do
      opts = new_options(effort: :xhigh, model: "opus")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "xhigh"
    end

    test "allows :xhigh effort on opus[1m]" do
      opts = new_options(effort: :xhigh, model: "opus[1m]")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :max effort on claude-opus-4-7" do
      opts = new_options(effort: :max, model: "claude-opus-4-7")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :max effort on opus[1m]" do
      opts = new_options(effort: :max, model: "opus[1m]")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :max effort on sonnet" do
      opts = new_options(effort: :max, model: "sonnet")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "max"
    end

    test "allows :max effort on sonnet[1m]" do
      opts = new_options(effort: :max, model: "sonnet[1m]")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :xhigh effort on sonnet" do
      opts = new_options(effort: :xhigh, model: "sonnet")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "xhigh"
    end

    test "allows :xhigh effort on claude-sonnet-5" do
      opts = new_options(effort: :xhigh, model: "claude-sonnet-5")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows :xhigh effort on sonnet short form" do
      opts = new_options(effort: :xhigh, model: "sonnet")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "xhigh"
    end

    test "allows :xhigh effort on fable" do
      opts = new_options(effort: :xhigh, model: "fable")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "xhigh"
    end

    test "emits effort for an unregistered custom model (trusts the caller)" do
      opts = new_options(effort: :xhigh, model: "claude-haiku-new-2027")
      args = Options.to_args(opts)
      assert "--effort" in args
      idx = Enum.find_index(args, &(&1 == "--effort"))
      assert Enum.at(args, idx + 1) == "xhigh"
    end

    test "allows effort on sonnet" do
      opts = new_options(effort: :low, model: "sonnet")
      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "allows effort when model is nil and the default model supports it" do
      TestEnvHelpers.with_system_env(
        [{Env.provider_backend(), "anthropic"}, {Env.anthropic_model(), "sonnet"}],
        fn ->
          opts = Options.new(effort: :high, model: nil)
          args = Options.to_args(opts)
          assert "--effort" in args
        end
      )
    end

    test "allows :max effort when model is nil and env default is opus" do
      TestEnvHelpers.with_system_env(
        [{Env.provider_backend(), "anthropic"}, {Env.anthropic_model(), "opus"}],
        fn ->
          opts = Options.new(effort: :max, model: nil)
          args = Options.to_args(opts)
          assert "--effort" in args
        end
      )
    end

    test "allows :max effort when model is nil and registry default is sonnet" do
      TestEnvHelpers.with_system_env(
        [{Env.provider_backend(), "anthropic"}, {Env.anthropic_model(), nil}],
        fn ->
          opts = Options.new(effort: :max, model: nil, provider_backend: :anthropic)
          args = Options.to_args(opts)
          assert "--effort" in args
        end
      )
    end

    test "allows :xhigh effort when model is nil and registry default is sonnet" do
      TestEnvHelpers.with_system_env(
        [{Env.provider_backend(), "anthropic"}, {Env.anthropic_model(), nil}],
        fn ->
          opts = Options.new(effort: :xhigh, model: nil, provider_backend: :anthropic)
          args = Options.to_args(opts)
          assert "--effort" in args
        end
      )
    end

    test "uses the resolved payload model when gating :max" do
      opts =
        new_options(
          effort: :max,
          model: nil,
          model_payload: resolved_payload!("sonnet")
        )

      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "uses the resolved payload model when gating :xhigh (sonnet payload allows it)" do
      opts =
        new_options(
          effort: :xhigh,
          model: nil,
          model_payload: resolved_payload!("sonnet")
        )

      args = Options.to_args(opts)
      assert "--effort" in args
    end

    test "uses the resolved payload model when gating Haiku effort" do
      opts =
        new_options(
          effort: :high,
          model: nil,
          model_payload: resolved_payload!("claude-haiku-4-5")
        )

      log =
        capture_log(fn ->
          args = Options.to_args(opts)
          refute "--effort" in args
        end)

      assert log =~ "is not supported for model claude-haiku-4-5-20251001"
    end
  end

  defp resolved_payload!(model) do
    {:ok, payload} = CliSubprocessCore.ModelRegistry.build_arg_payload(:claude, model, [])
    payload
  end
end
