defmodule Weatherdisp.WeatherStats do
  defstruct [
    :interval,
    :relative_humidity_2m,
    :temperature_2m,
    :time
  ]

  def from_json(json) do
    try do
      current = %Weatherdisp.WeatherStats{
        interval: Map.fetch!(json, "interval"),
        relative_humidity_2m: Map.fetch!(json, "relative_humidity_2m"),
        temperature_2m: Map.fetch!(json, "temperature_2m"),
        time: Map.fetch!(json, "time"),
      }

      {:ok, current}
    rescue
      e in RuntimeError -> IO.puts(e.message)
      {:err, %Weatherdisp.WeatherStats{}}
    end
  end
end

defmodule Weatherdisp.WeatherUnits do
  @temperature_leading_char "Â"

  defstruct [
    interval: "seconds",
    relative_humidity_2m: "%",
    temperature_2m: "°C",
    time: "iso8601"
  ]

  def from_json(json) do
    try do
      current = %Weatherdisp.WeatherUnits{
        interval: Map.fetch!(json, "interval"),
        relative_humidity_2m: Map.fetch!(json, "relative_humidity_2m"),
        temperature_2m: Map.fetch!(json, "temperature_2m")
          |> String.replace(@temperature_leading_char, ""),
        time: Map.fetch!(json, "time"),
      }

      {:ok, current}
    rescue
      e in RuntimeError -> IO.puts(e.message)
      {:err, %Weatherdisp.WeatherUnits{}}
    end
  end
end

defmodule Weatherdisp.CurrentWeather do
  defstruct [
    :current,
    :current_units,
    :elevation,
    :generationtime_ms,
    :latitude,
    :longitude,
    :timezone,
    :timezone_abbreviation,
    :utc_offset_seconds
  ]

  def from_json(json) do
    try do
      stats_json = Map.fetch!(json, "current")
      {:ok, stats} = Weatherdisp.WeatherStats.from_json(stats_json)

      stats_units_json = Map.fetch!(json, "current_units")
      {:ok, stats_units} = Weatherdisp.WeatherUnits.from_json(stats_units_json)

      current = %Weatherdisp.CurrentWeather{
        current: stats,
        current_units: stats_units,
        elevation: Map.fetch!(json, "elevation"),
        generationtime_ms: Map.fetch!(json, "generationtime_ms"),
        latitude: Map.fetch!(json, "latitude"),
        longitude: Map.fetch!(json, "longitude"),
        timezone: Map.fetch!(json, "timezone"),
        timezone_abbreviation: Map.fetch!(json, "timezone_abbreviation"),
        utc_offset_seconds: Map.fetch!(json, "utc_offset_seconds")
      }

      {:ok, current}
    rescue
      e in RuntimeError -> IO.puts(e.message)
      {:err, %Weatherdisp.CurrentWeather{}}
    end
  end
end
