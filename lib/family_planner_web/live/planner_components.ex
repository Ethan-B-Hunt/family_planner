defmodule FamilyPlannerWeb.PlannerComponents do
  @moduledoc "Shared pieces used by all the planner pages."

  use Phoenix.Component

  @tabs [
    {:calendar, "Calendar", "/"},
    {:todos, "To-Do", "/todos"},
    {:groceries, "Groceries", "/groceries"},
    {:dinners, "Dinners", "/dinners"}
  ]

  @doc "The page wrapper with the title and tabs at the top."
  attr :active, :atom, required: true
  slot :inner_block, required: true

  def planner_page(assigns) do
    assigns = assign(assigns, :tabs, @tabs)

    ~H"""
    <div class="mx-auto max-w-5xl rounded-xl bg-white p-4 text-gray-900 shadow-sm sm:p-6">
      <p class="mb-3 text-2xl font-bold text-indigo-700">Family Planner</p>
      <nav class="mb-6 flex flex-wrap gap-2 border-b border-gray-200 pb-3">
        <.link
          :for={{key, label, path} <- @tabs}
          navigate={path}
          class={[
            "rounded-md px-3 py-2 text-sm font-medium",
            if(key == @active,
              do: "bg-indigo-600 text-white",
              else: "text-gray-700 hover:bg-gray-100"
            )
          ]}
        >
          <%= label %>
        </.link>
      </nav>
      <%= render_slot(@inner_block) %>
    </div>
    """
  end

  @doc "A round check box button. Shows a check mark when `checked` is true."
  attr :checked, :boolean, required: true
  attr :rest, :global

  def check_button(assigns) do
    ~H"""
    <button
      type="button"
      class={[
        "flex h-6 w-6 shrink-0 items-center justify-center rounded-full border-2 text-sm",
        if(@checked,
          do: "border-green-600 bg-green-600 text-white",
          else: "border-gray-300 hover:border-green-600"
        )
      ]}
      {@rest}
    >
      <span :if={@checked}>&#10003;</span>
    </button>
    """
  end

  @doc "Tailwind classes for text inputs."
  def input_class,
    do:
      "w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-900 " <>
        "focus:border-indigo-500 focus:outline-none focus:ring-1 focus:ring-indigo-500"

  @doc "Tailwind classes for the main buttons."
  def button_class,
    do:
      "whitespace-nowrap rounded-md bg-indigo-600 px-4 py-2 text-sm font-medium text-white " <>
        "hover:bg-indigo-700"

  @doc "Turns changeset errors into one readable sentence."
  def error_text(%Ecto.Changeset{} = changeset) do
    changeset
    |> Ecto.Changeset.traverse_errors(fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
    |> Enum.map_join(", ", fn {field, messages} ->
      "#{Phoenix.Naming.humanize(field)} #{Enum.join(messages, ", ")}"
    end)
  end

  @doc "Shows a time like 2:30 PM, or nothing for all-day events."
  def format_time(nil), do: "All day"
  def format_time(%Time{} = time), do: Calendar.strftime(time, "%-I:%M %p")
end
