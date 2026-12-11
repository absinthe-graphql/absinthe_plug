defmodule Absinthe.Plug.BatchingDefaultsTest do
  # Not async: the warnings are emitted once per VM and tracked in
  # `:persistent_term`, which these tests reset.
  use ExUnit.Case, async: false
  import ExUnit.CaptureIO
  alias Absinthe.Plug.TestSchema

  setup do
    reset_warnings()
    on_exit(&reset_warnings/0)
  end

  defp reset_warnings do
    for option <- [:batching, :max_batch_size] do
      :persistent_term.erase({Absinthe.Plug, :warned_default_change, option})
    end
  end

  defp init_warnings(opts) do
    capture_io(:stderr, fn -> Absinthe.Plug.init([schema: TestSchema] ++ opts) end)
  end

  test "warns about both defaults when neither option is set" do
    output = init_warnings([])

    assert output =~ "default for `:batching` will change from `true` to `false`"
    assert output =~ "default for `:max_batch_size` will change from `:infinity` to `10`"
  end

  test "keeps the current defaults when the options are unset" do
    capture_io(:stderr, fn ->
      config = Absinthe.Plug.init(schema: TestSchema)

      assert config.batching == true
      assert config.max_batch_size == :infinity
    end)
  end

  test "warns only once per VM" do
    assert init_warnings([]) =~ "`:batching`"
    assert init_warnings([]) == ""
  end

  test "warns only about max_batch_size when batching is enabled explicitly" do
    output = init_warnings(batching: true)

    refute output =~ "`:batching`"
    assert output =~ "`:max_batch_size`"
  end

  test "does not warn about max_batch_size when batching is disabled" do
    assert init_warnings(batching: false) == ""
  end

  test "does not warn when both options are set" do
    assert init_warnings(batching: true, max_batch_size: 10) == ""
  end
end
