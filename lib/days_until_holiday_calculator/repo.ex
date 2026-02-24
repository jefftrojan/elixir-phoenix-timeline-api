defmodule DaysUntilHolidayCalculator.Repo do
  use Ecto.Repo,
    otp_app: :days_until_holiday_calculator,
    adapter: Ecto.Adapters.Postgres
end
