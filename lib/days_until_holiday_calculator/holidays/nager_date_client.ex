defmodule DaysUntilHolidayCalculator.Holidays.NagerDateClient do
  @moduledoc false

  @base_url "https://date.nager.at/api/v3/PublicHolidays"

  def fetch_us_holidays(year) when is_integer(year) do
    case Req.get(url: "#{@base_url}/#{year}/US") do
      {:ok, %Req.Response{status: 200, body: body}} when is_list(body) ->
        decode_holidays(body)

      {:ok, %Req.Response{status: status}} ->
        {:error, "Holiday service returned unexpected status #{status}."}

      {:error, reason} ->
        {:error, "Holiday service request failed: #{Exception.message(reason)}"}
    end
  end

  defp decode_holidays(holidays) do
    holidays
    |> Enum.reduce_while({:ok, []}, fn holiday, {:ok, acc} ->
      with %{"name" => name, "date" => date_string}
           when is_binary(name) and is_binary(date_string) <- holiday,
           {:ok, date} <- Date.from_iso8601(date_string) do
        {:cont, {:ok, [%{name: name, date: date} | acc]}}
      else
        _ -> {:halt, {:error, "Holiday service returned malformed data."}}
      end
    end)
    |> case do
      {:ok, parsed} -> {:ok, Enum.reverse(parsed)}
      {:error, _} = error -> error
    end
  end
end
