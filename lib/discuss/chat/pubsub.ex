defmodule DiscussWeb.Chat.ChatPubSub do

  defp topic(room_id) do
    "room:#{room_id}"
  end

  def subscribe(room_id) do
    Phoenix.PubSub.subscribe(Discuss.PubSub, topic(room_id))
  end

  def broadcast_message(user, message, room_id) do
    Phoenix.PubSub.broadcast(Discuss.PubSub, topic(room_id), {
      :new_msg, user, message
    })
  end
end
