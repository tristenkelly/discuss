defmodule DiscussWeb.ChatLive.Index do
  use DiscussWeb, :live_view


  def render(assigns) do
    ~H"""
    <div class="h-full flex bg-gray-950 text-white">

      <!-- LEFT SIDEBAR (Channels) -->
      <aside class="w-64 border-r border-gray-800 flex flex-col bg-gray-950">
        <div class="px-4 py-3 font-bold text-gray-200 border-b border-gray-800">
          Channels
        </div>

        <ul class="flex-1 overflow-y-auto p-3 space-y-0">
        <li class="px-3 py-2 rounded-md text-purple-300 hover:bg-gray-800 transition">
        <.link navigate={~p"/chat/new"}>Create channel</.link>
        </li>
          <li :for={room <- @rooms}
              class="px-3 py-2 rounded-md text-gray-300 hover:bg-gray-800 transition">
            <.link navigate={~p"/chat/#{room.id}"}>
              # <%= room.title %>
            </.link>
          </li>
        </ul>
      </aside>

      <!-- CENTER CHAT -->
      <section class="flex flex-col flex-1">

        <!-- HEADER -->
        <div class="h-14 px-4 flex items-center border-b border-gray-800 bg-gray-950">
          <span class="font-semibold text-gray-200">
            # <%= @room.title %>
          </span>
        </div>

        <!-- MESSAGES -->
        <div
          id="messages"
          phx-update="stream"
          class="flex-1 overflow-y-auto px-4 py-4 space-y-3 bg-gray-950"
        >
      <div :for={{id, message} <- @streams.messages}
          id={id}
          class="flex flex-col">

      <div class="flex items-baseline space-x-2">
        <div class="relative group inline-block">
          <span class="font-semibold text-indigo-400 cursor-pointer">
            <%= message.user.username || "unknown" %>
          </span>

          <!-- Hover Card -->
          <div class="
            invisible opacity-0
            group-hover:visible group-hover:opacity-100
            transition-all duration-150
            absolute left-0 top-7 z-50
            w-64
            rounded-xl border border-gray-700
            bg-gray-900 shadow-2xl
            p-4
          ">
            <div class="flex items-center space-x-3">
              <div class="w-12 h-12 rounded-full bg-indigo-500 flex items-center justify-center font-bold">
                <%= String.first(message.user.username || "?") %>
              </div>

              <div>
                <div class="font-semibold text-white">
                  <%= message.user.username %>
                </div>

                <div class="text-sm text-gray-400">
                  Joined <%= Calendar.strftime(message.user.inserted_at, "%b %d, %Y") %>
                </div>
              </div>
            </div>

            <div class="mt-3 text-sm text-gray-300">
              <!--Some user bio or status here-->
            </div>
          </div>
        </div>
      </div>

      <div class="text-gray-200 pl-0.5">
        <%= message.content %>
      </div>
    </div>
    </div>

        <!-- INPUT -->
        <form phx-submit="send"
              class="p-3 border-t border-gray-800 bg-gray-950 flex items-center space-x-2">

          <input
            type="text"
            name="msg"
            autocomplete="off"
            placeholder={"Send a message to ##{@room.title}..."}
            class="flex-1 bg-gray-800 text-white px-4 py-2 rounded-md outline-none focus:ring-2 focus:ring-indigo-500"
          />

          <button class="bg-indigo-600 hover:bg-indigo-500 px-4 py-2 rounded-md font-medium">
            Send
          </button>
        </form>

      </section>

      <!-- RIGHT SIDEBAR (Online Users) -->
      <aside class="w-64 border-l border-gray-800 flex flex-col bg-gray-950">
        <div class="px-4 py-3 font-bold text-gray-200 border-b border-gray-800">
          Online
        </div>

        <ul class="flex-1 overflow-y-auto p-3 space-y-1">
          <li :for={user <- @users}
              class="px-3 py-2 rounded-md text-gray-300">
            <span class="inline-block w-2 h-2 bg-green-500 rounded-full mr-2"></span>
            <%= user %>
          </li>
        </ul>
      </aside>

    </div>
    """
  end

  def mount(_params, _session, socket) do
    scope = socket.assigns.current_scope
    room = Discuss.ChatSpace.get_room!(scope, 1)
    if connected?(socket) do
      DiscussWeb.Chat.ChatPubSub.subscribe(room.id)

      user = scope.user

      DiscussWeb.Presence.track(self(), "#{room.title}", user.username, %{
        joined_at: DateTime.utc_now()
      })
    end

    presences = DiscussWeb.Presence.list("#{room.title}")
    messages = Discuss.Chat.list_messages(scope, room.id)
    rooms = Discuss.ChatSpace.list_rooms(scope)

    socket =
      socket
      |> assign(:rooms, rooms)
      |> assign(:room, room)
      |> assign(:messages, [])
      |> assign(:input, "")
      |> assign(:users, Map.keys(presences))

    {:ok, socket
      |> stream(:messages, messages)}
  end

def handle_event("send", %{"msg" => msg}, socket) do
  scope = socket.assigns.current_scope
  room = socket.assigns.room
  temp = %{
    id: System.unique_integer([:positive]),
    content: msg,
    user: scope.user,
    room_id: room
  }

  socket =
    stream_insert(socket, :messages, temp)

  Task.start(fn ->
    Discuss.Chat.create_message(scope, room.id, %{"content" => msg})
  end)

  {:noreply, socket}
end

def handle_info({:new_msg, user, msg}, socket) do
  message = %{
    id: System.unique_integer([:positive]),
    user: user,
    content: msg
  }

  {:noreply,
   stream_insert(socket, :messages, message)}
end

  def handle_info(%{event: "presence_diff"}, socket) do
    room = socket.assigns.room
    presences = DiscussWeb.Presence.list("#{room.title}")
    {:noreply, assign(socket, :users, Map.keys(presences))}
  end
end
