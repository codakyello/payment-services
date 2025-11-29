defmodule PaymentServicesWeb.PaymentControllerTest do
  use PaymentServicesWeb.ConnCase

  import PaymentServices.PaymentsFixtures
  alias PaymentServices.Payments.Payment

  @create_attrs %{
    status: "some status",
    reference: "some reference",
    cost: 120.5
  }
  @update_attrs %{
    status: "some updated status",
    reference: "some updated reference",
    cost: 456.7
  }
  @invalid_attrs %{status: nil, reference: nil, cost: nil}

  setup %{conn: conn} do
    {:ok, conn: put_req_header(conn, "accept", "application/json")}
  end

  describe "index" do
    test "lists all payments", %{conn: conn} do
      conn = get(conn, ~p"/api/payments")
      assert json_response(conn, 200)["data"] == []
    end
  end

  describe "create payment" do
    test "renders payment when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/api/payments", payment: @create_attrs)
      assert %{"id" => id} = json_response(conn, 201)["data"]

      conn = get(conn, ~p"/api/payments/#{id}")

      assert %{
               "id" => ^id,
               "cost" => 120.5,
               "reference" => "some reference",
               "status" => "some status"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/api/payments", payment: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "update payment" do
    setup [:create_payment]

    test "renders payment when data is valid", %{conn: conn, payment: %Payment{id: id} = payment} do
      conn = put(conn, ~p"/api/payments/#{payment}", payment: @update_attrs)
      assert %{"id" => ^id} = json_response(conn, 200)["data"]

      conn = get(conn, ~p"/api/payments/#{id}")

      assert %{
               "id" => ^id,
               "cost" => 456.7,
               "reference" => "some updated reference",
               "status" => "some updated status"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn, payment: payment} do
      conn = put(conn, ~p"/api/payments/#{payment}", payment: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "delete payment" do
    setup [:create_payment]

    test "deletes chosen payment", %{conn: conn, payment: payment} do
      conn = delete(conn, ~p"/api/payments/#{payment}")
      assert response(conn, 204)

      assert_error_sent 404, fn ->
        get(conn, ~p"/api/payments/#{payment}")
      end
    end
  end

  defp create_payment(_) do
    payment = payment_fixture()

    %{payment: payment}
  end
end
