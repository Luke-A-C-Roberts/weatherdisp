defmodule Weatherdisp.ConsoleInput do
  @quit_strings ["q", "Q"]

  def start_link,
    do: spawn_link(fn -> loop() end)

  defp loop do
    input = IO.gets("")
    if Enum.member?(@quit_strings, input) do
      System.stop()
    else
      loop()
    end
  end
end
