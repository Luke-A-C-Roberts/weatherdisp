defmodule WeatherdispTest do
  use ExUnit.Case
  doctest Weatherdisp

  test "greets the world" do
    assert Weatherdisp.hello() == :world
  end
end
