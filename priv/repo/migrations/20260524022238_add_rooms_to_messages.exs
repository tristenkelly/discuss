defmodule Discuss.Repo.Migrations.AddRoomsToMessages do
  use Ecto.Migration

  def change do
    alter table(:messages) do
      add :room_id, references(:rooms, on_delete: :delete_all), null: false
    end

    create index(:messages, [:room_id])
  end
end
