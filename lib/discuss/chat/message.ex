defmodule Discuss.Chat.Message do
  use Ecto.Schema
  import Ecto.Changeset

  schema "messages" do
    field :content, :string

    belongs_to :user, Discuss.Accounts.User
    belongs_to :room, Discuss.ChatSpace.Room

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(message, attrs, user_scope, room_id) do
    message
    |> cast(attrs, [:content])
    |> validate_required([:content])
    |> put_change(:user_id, user_scope.user.id)
    |> put_change(:room_id, room_id)
  end
end
