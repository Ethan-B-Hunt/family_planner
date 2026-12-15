defmodule FamilyPlannerWeb.PageController do
  use FamilyPlannerWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
