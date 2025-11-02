defmodule ResilientCart.Repo do
  use Ecto.Repo,
    otp_app: :resilient_cart,
    adapter: Ecto.Adapters.Postgres
end
