defmodule ResilientCartWeb.ChaosController do
  use ResilientCartWeb, :controller

  def kill(conn, %{"cart_id" => cart_id}) do
    case Registry.lookup(ResilientCart.Registry, cart_id) do
      [{pid, _}] ->
        Process.exit(pid, :kill)
        :telemetry.execute([:chaos, :process_killed], %{}, %{cart_id: cart_id})
        json(conn, %{status: "killed", cart_id: cart_id})
      [] ->
        json(conn, %{error: "cart not found"})
    end
  end
end
