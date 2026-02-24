defmodule DaysUntilHolidayCalculator.Holidays do
  @moduledoc false

  import Ecto.Query, warn: false

  alias DaysUntilHolidayCalculator.Holidays.HolidayLookup
  alias DaysUntilHolidayCalculator.Holidays.NagerDateClient
  alias DaysUntilHolidayCalculator.Repo

  def list_lookups do
    HolidayLookup
    |> order_by([lookup], desc: lookup.inserted_at)
    |> Repo.all()
  end

  def create_lookup(attrs) do
    %HolidayLookup{}
    |> HolidayLookup.changeset(attrs)
    |> Repo.insert()
  end

  def list_us_holidays(year \\ Date.utc_today().year) do
    NagerDateClient.fetch_us_holidays(year)
  end

  def days_until(holiday_date, from_date \\ Date.utc_today()) do
    Date.diff(holiday_date, from_date)
  end
end
