defmodule DaysUntilHolidayCalculator.Holidays.HolidayLookup do
  use Ecto.Schema
  import Ecto.Changeset

  schema "holiday_lookups" do
    field :holiday_name, :string
    field :holiday_date, :date
    field :days_until, :integer

    timestamps(type: :utc_datetime_usec)
  end

  def changeset(holiday_lookup, attrs) do
    holiday_lookup
    |> cast(attrs, [:holiday_name, :holiday_date, :days_until])
    |> validate_required([:holiday_name, :holiday_date, :days_until])
  end
end
