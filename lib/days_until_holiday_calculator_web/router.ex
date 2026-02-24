defmodule DaysUntilHolidayCalculatorWeb.Router do
  use DaysUntilHolidayCalculatorWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DaysUntilHolidayCalculatorWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", DaysUntilHolidayCalculatorWeb do
    pipe_through :browser

    live "/", HolidayLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", DaysUntilHolidayCalculatorWeb do
  #   pipe_through :api
  # end
end
