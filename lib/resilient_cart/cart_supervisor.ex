defmodule ResilientCart.CartSupervisor do
  use Supervisor

  def start_link(opts) do
    Supervisor.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @impl true
  def init(_opts) do
    children = []
    Supervisor.init(children, strategy: :one_for_one)
  end

  def start_cart(cart_id) do
    IO.puts("=== SUPERVISOR: Iniciando carrinho #{cart_id} ===")

    spec = %{
      id: cart_id,
      start: {ResilientCart.CartServer, :start_link, [cart_id]},
      restart: :transient
    }

    result = Supervisor.start_child(__MODULE__, spec)

    IO.puts("=== SUPERVISOR: Resultado: #{inspect(result)} ===")

    result
  end
end
