defmodule Discuss.ChatFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Discuss.Chat` context.
  """

  @doc """
  Generate a message.
  """
  def message_fixture(scope, attrs \\ %{}, room_id) do
    attrs =
      Enum.into(attrs, %{
        content: "some content"
      })

    {:ok, message} = Discuss.Chat.create_message(scope, attrs, room_id)
    message
  end
end
