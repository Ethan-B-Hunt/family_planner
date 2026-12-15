defmodule FamilyPlannerWeb.CalendarLive do
  use FamilyPlannerWeb, :live_view

  import FamilyPlannerWeb.PlannerComponents

  alias FamilyPlanner.Planner

  @impl true
  def mount(_params, _session, socket) do
    today = Planner.today()

    {:ok,
     socket
     |> assign(page_title: "Calendar", today: today, selected: today, form_key: 0, error: nil)
     |> load_month(Date.beginning_of_month(today))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.planner_page active={:calendar}>
      <div class="mb-4 flex items-center justify-between">
        <button
          phx-click="prev_month"
          class="rounded-md border border-gray-300 px-3 py-1 hover:bg-gray-100"
          aria-label="Previous month"
        >
          &larr;
        </button>
        <div class="text-center">
          <h1 class="text-xl font-semibold"><%= Calendar.strftime(@month, "%B %Y") %></h1>
          <button phx-click="today" class="text-sm text-indigo-600 hover:underline">
            Go to today
          </button>
        </div>
        <button
          phx-click="next_month"
          class="rounded-md border border-gray-300 px-3 py-1 hover:bg-gray-100"
          aria-label="Next month"
        >
          &rarr;
        </button>
      </div>

      <div class="grid grid-cols-7 text-center text-xs font-semibold uppercase text-gray-500">
        <div :for={name <- ~w(Sun Mon Tue Wed Thu Fri Sat)} class="py-1"><%= name %></div>
      </div>

      <div class="grid grid-cols-7 gap-px overflow-hidden rounded-lg border border-gray-200 bg-gray-200">
        <button
          :for={day <- @days}
          type="button"
          phx-click="select_day"
          phx-value-date={Date.to_iso8601(day)}
          class={[
            "flex min-h-[5rem] flex-col items-start gap-0.5 overflow-hidden p-1 text-left text-xs sm:min-h-[6rem]",
            day_class(day, @month, @selected)
          ]}
        >
          <span class={[
            "flex h-6 w-6 items-center justify-center rounded-full text-sm",
            day == @today && "bg-indigo-600 font-bold text-white"
          ]}>
            <%= day.day %>
          </span>
          <span
            :for={event <- Enum.take(Map.get(@events_by_date, day, []), 2)}
            class="w-full truncate rounded bg-indigo-100 px-1 text-indigo-800"
          >
            <%= event.title %>
          </span>
          <span :if={length(Map.get(@events_by_date, day, [])) > 2} class="text-gray-500">
            +<%= length(Map.get(@events_by_date, day, [])) - 2 %> more
          </span>
          <span
            :if={@dinners_by_date[day]}
            class="w-full truncate rounded bg-amber-100 px-1 text-amber-800"
          >
            &#127869; <%= @dinners_by_date[day].meal %>
          </span>
        </button>
      </div>

      <div class="mt-6 grid gap-6 md:grid-cols-2">
        <section>
          <h2 class="text-lg font-semibold"><%= Calendar.strftime(@selected, "%A, %B %-d") %></h2>
          <p :if={@day_events == []} class="mt-2 text-sm text-gray-500">Nothing planned yet.</p>
          <ul class="mt-2 space-y-2">
            <li
              :for={event <- @day_events}
              class="flex items-start justify-between gap-2 rounded-md border border-gray-200 p-2"
            >
              <div>
                <p class="font-medium"><%= event.title %></p>
                <p class="text-sm text-gray-500">
                  <%= format_time(event.time) %>
                  <%= if event.notes, do: " · " <> event.notes %>
                </p>
              </div>
              <button
                phx-click="delete_event"
                phx-value-id={event.id}
                data-confirm="Delete this event?"
                class="text-sm text-red-600 hover:underline"
              >
                Delete
              </button>
            </li>
          </ul>
        </section>

        <section class="space-y-4">
          <form
            id={"dinner-form-#{@selected}"}
            phx-submit="save_dinner"
            class="rounded-md border border-gray-200 p-3"
          >
            <label for="dinner-meal" class="block text-sm font-medium">&#127869; Dinner</label>
            <div class="mt-1 flex gap-2">
              <input
                id="dinner-meal"
                type="text"
                name="meal"
                value={@day_dinner && @day_dinner.meal}
                placeholder="What's for dinner?"
                class={input_class()}
              />
              <button class={button_class()}>Save</button>
            </div>
          </form>

          <form
            id={"event-form-#{@form_key}"}
            phx-submit="add_event"
            class="space-y-2 rounded-md border border-gray-200 p-3"
          >
            <p class="text-sm font-medium">Add an event</p>
            <input
              type="text"
              name="event[title]"
              placeholder="What's happening?"
              required
              class={input_class()}
            />
            <div class="flex gap-2">
              <input type="time" name="event[time]" class={input_class()} />
              <input
                type="text"
                name="event[notes]"
                placeholder="Notes (optional)"
                class={input_class()}
              />
            </div>
            <button class={button_class()}>
              Add to <%= Calendar.strftime(@selected, "%b %-d") %>
            </button>
          </form>

          <p :if={@error} class="text-sm text-red-600"><%= @error %></p>
        </section>
      </div>
    </.planner_page>
    """
  end

  @impl true
  def handle_event("prev_month", _params, socket) do
    month = socket.assigns.month |> Date.add(-1) |> Date.beginning_of_month()
    {:noreply, load_month(socket, month)}
  end

  def handle_event("next_month", _params, socket) do
    month = socket.assigns.month |> Date.end_of_month() |> Date.add(1)
    {:noreply, load_month(socket, month)}
  end

  def handle_event("today", _params, socket) do
    today = Planner.today()

    {:noreply,
     socket
     |> assign(today: today, selected: today, error: nil)
     |> load_month(Date.beginning_of_month(today))}
  end

  def handle_event("select_day", %{"date" => iso_date}, socket) do
    case Date.from_iso8601(iso_date) do
      {:ok, date} ->
        socket = assign(socket, selected: date, error: nil)

        # clicking a grey day from the next/previous month jumps to that month
        if Date.beginning_of_month(date) == socket.assigns.month do
          {:noreply, load_day(socket)}
        else
          {:noreply, load_month(socket, Date.beginning_of_month(date))}
        end

      {:error, _} ->
        {:noreply, socket}
    end
  end

  def handle_event("add_event", %{"event" => params}, socket) do
    params = Map.put(params, "date", Date.to_iso8601(socket.assigns.selected))

    case Planner.create_event(params) do
      {:ok, _event} ->
        {:noreply,
         socket
         |> assign(error: nil, form_key: socket.assigns.form_key + 1)
         |> load_month(socket.assigns.month)}

      {:error, changeset} ->
        {:noreply, assign(socket, error: error_text(changeset))}
    end
  end

  def handle_event("delete_event", %{"id" => id}, socket) do
    id |> Planner.get_event!() |> Planner.delete_event()
    {:noreply, load_month(socket, socket.assigns.month)}
  end

  def handle_event("save_dinner", %{"meal" => meal}, socket) do
    case Planner.set_dinner(socket.assigns.selected, meal) do
      {:ok, _dinner} ->
        {:noreply, socket |> assign(error: nil) |> load_month(socket.assigns.month)}

      {:error, changeset} ->
        {:noreply, assign(socket, error: error_text(changeset))}
    end
  end

  # Loads every day shown in the month grid (including the grey days
  # from the months before and after) plus the selected day's details.
  defp load_month(socket, month) do
    first = Date.beginning_of_week(month, :sunday)
    last = month |> Date.end_of_month() |> Date.end_of_week(:sunday)

    socket
    |> assign(
      month: month,
      days: Enum.to_list(Date.range(first, last)),
      events_by_date: first |> Planner.list_events_between(last) |> Enum.group_by(& &1.date),
      dinners_by_date: Planner.dinners_by_date(first, last)
    )
    |> load_day()
  end

  defp load_day(socket) do
    date = socket.assigns.selected

    assign(socket,
      day_events: Planner.list_events_on(date),
      day_dinner: Planner.get_dinner_on(date)
    )
  end

  defp day_class(day, month, selected) do
    cond do
      day == selected -> "bg-indigo-50 ring-2 ring-inset ring-indigo-500"
      day.month != month.month -> "bg-gray-50 text-gray-400 hover:bg-gray-100"
      true -> "bg-white hover:bg-gray-50"
    end
  end
end
