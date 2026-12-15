defmodule FamilyPlannerWeb.DinnerLive do
  use FamilyPlannerWeb, :live_view

  import FamilyPlannerWeb.PlannerComponents

  alias FamilyPlanner.Planner

  @impl true
  def mount(_params, _session, socket) do
    today = Planner.today()

    {:ok,
     socket
     |> assign(page_title: "Dinners", today: today, saved: nil, error: nil)
     |> load_week(Date.beginning_of_week(today, :sunday))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.planner_page active={:dinners}>
      <div class="mx-auto max-w-xl">
        <div class="mb-4 flex items-center justify-between">
          <button
            phx-click="prev_week"
            class="rounded-md border border-gray-300 px-3 py-1 hover:bg-gray-100"
            aria-label="Previous week"
          >
            &larr;
          </button>
          <div class="text-center">
            <h1 class="text-xl font-semibold">Dinner Planner</h1>
            <p class="text-sm text-gray-500">
              <%= Calendar.strftime(@week_start, "%b %-d") %> – <%= Calendar.strftime(
                Date.add(@week_start, 6),
                "%b %-d"
              ) %>
            </p>
            <button phx-click="this_week" class="text-sm text-indigo-600 hover:underline">
              This week
            </button>
          </div>
          <button
            phx-click="next_week"
            class="rounded-md border border-gray-300 px-3 py-1 hover:bg-gray-100"
            aria-label="Next week"
          >
            &rarr;
          </button>
        </div>

        <p :if={@error} class="mb-2 text-sm text-red-600"><%= @error %></p>

        <div class="space-y-2">
          <form
            :for={day <- @days}
            id={"dinner-#{day}"}
            phx-submit="save"
            class={[
              "flex items-center gap-3 rounded-md border p-2",
              if(day == @today, do: "border-indigo-400 bg-indigo-50", else: "border-gray-200")
            ]}
          >
            <input type="hidden" name="date" value={Date.to_iso8601(day)} />
            <div class="w-24 shrink-0">
              <p class="font-medium"><%= Calendar.strftime(day, "%A") %></p>
              <p class="text-xs text-gray-500">
                <%= Calendar.strftime(day, "%b %-d") %>
                <span :if={day == @today} class="font-semibold text-indigo-600">· Today</span>
              </p>
            </div>
            <input
              type="text"
              name="meal"
              value={@dinners[day] && @dinners[day].meal}
              placeholder="What's for dinner?"
              class={input_class()}
            />
            <button class={button_class()}>Save</button>
            <span :if={@saved == day} class="text-sm text-green-600">&#10003;</span>
          </form>
        </div>
        <p class="mt-3 text-xs text-gray-500">
          Tip: clear a box and press Save to remove that day's dinner. Dinners also show on the calendar.
        </p>
      </div>
    </.planner_page>
    """
  end

  @impl true
  def handle_event("prev_week", _params, socket) do
    {:noreply, socket |> assign(saved: nil) |> load_week(Date.add(socket.assigns.week_start, -7))}
  end

  def handle_event("next_week", _params, socket) do
    {:noreply, socket |> assign(saved: nil) |> load_week(Date.add(socket.assigns.week_start, 7))}
  end

  def handle_event("this_week", _params, socket) do
    today = Planner.today()

    {:noreply,
     socket
     |> assign(today: today, saved: nil)
     |> load_week(Date.beginning_of_week(today, :sunday))}
  end

  def handle_event("save", %{"date" => iso_date, "meal" => meal}, socket) do
    with {:ok, date} <- Date.from_iso8601(iso_date),
         {:ok, _dinner} <- Planner.set_dinner(date, meal) do
      {:noreply, socket |> assign(saved: date, error: nil) |> load_week(socket.assigns.week_start)}
    else
      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, error: error_text(changeset))}

      {:error, _reason} ->
        {:noreply, assign(socket, error: "That date doesn't look right.")}
    end
  end

  defp load_week(socket, week_start) do
    week_end = Date.add(week_start, 6)

    assign(socket,
      week_start: week_start,
      days: Enum.to_list(Date.range(week_start, week_end)),
      dinners: Planner.dinners_by_date(week_start, week_end)
    )
  end
end
