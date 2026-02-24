defmodule DaysUntilHolidayCalculatorWeb.PageController do
  use DaysUntilHolidayCalculatorWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
