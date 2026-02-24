defmodule DaysUntilHolidayCalculatorWeb.PageControllerTest do
  use DaysUntilHolidayCalculatorWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Days Until Holiday Calculator"
  end
end
