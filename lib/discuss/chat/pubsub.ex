defmodule DiscussWeb.Chat.ChatPubSub do

  @topic "room:general"

  def subscribe do
    Phoenix.PubSub.subscribe(Discuss.PubSub, @topic)
  end

  def broadcast_message(user, message) do
    Phoenix.PubSub.broadcast(Discuss.PubSub, @topic, {
      :new_msg, user, message
    })
  end
end
