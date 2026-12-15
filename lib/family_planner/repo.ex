defmodule FamilyPlanner.Repo do
  use Ecto.Repo,
    otp_app: :family_planner,
    adapter: Ecto.Adapters.SQLite3
end
