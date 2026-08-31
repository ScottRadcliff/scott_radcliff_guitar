defmodule ScottRadcliffGuitarWeb.MusicControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase

  import ScottRadcliffGuitar.MusicAssetsFixtures

  @create_attrs %{title: "some title", url: "some url"}
  @update_attrs %{title: "some updated title", url: "some updated url"}
  @invalid_attrs %{title: nil, url: nil}

  describe "index" do
    test "lists all music_assets", %{conn: conn} do
      conn = get(conn, ~p"/music_assets")
      assert html_response(conn, 200) =~ "Recordings and selected performances"
      refute html_response(conn, 200) =~ "New Music"
    end
  end

  describe "new music" do
    setup [:register_and_log_in_user]

    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/admin/music_assets/new")
      assert html_response(conn, 200) =~ "New Music"
    end
  end

  describe "admin music index" do
    setup [:register_and_log_in_user, :create_music]

    test "lists music with management actions", %{conn: conn, music: music} do
      conn = get(conn, ~p"/admin/music_assets")
      response = html_response(conn, 200)

      assert response =~ music.title
      assert response =~ "New music"
      assert response =~ "Edit"
      assert response =~ "Delete"
    end
  end

  describe "create music" do
    setup [:register_and_log_in_user]

    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/admin/music_assets", music: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/music_assets/#{id}"

      conn = get(conn, ~p"/music_assets/#{id}")
      assert html_response(conn, 200) =~ "some title"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/admin/music_assets", music: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Music"
    end
  end

  describe "edit music" do
    setup [:register_and_log_in_user, :create_music]

    test "renders form for editing chosen music", %{conn: conn, music: music} do
      conn = get(conn, ~p"/admin/music_assets/#{music}/edit")
      assert html_response(conn, 200) =~ "Update this music entry"
    end
  end

  describe "update music" do
    setup [:register_and_log_in_user, :create_music]

    test "redirects when data is valid", %{conn: conn, music: music} do
      conn = put(conn, ~p"/admin/music_assets/#{music}", music: @update_attrs)
      assert redirected_to(conn) == ~p"/music_assets/#{music}"

      conn = get(conn, ~p"/music_assets/#{music}")
      assert html_response(conn, 200) =~ "some updated title"
    end

    test "renders errors when data is invalid", %{conn: conn, music: music} do
      conn = put(conn, ~p"/admin/music_assets/#{music}", music: @invalid_attrs)
      assert html_response(conn, 200) =~ "Update this music entry"
    end
  end

  describe "delete music" do
    setup [:register_and_log_in_user, :create_music]

    test "deletes chosen music", %{conn: conn, music: music} do
      conn = delete(conn, ~p"/admin/music_assets/#{music}")
      assert redirected_to(conn) == ~p"/admin/music_assets"

      assert_error_sent 404, fn ->
        get(conn, ~p"/music_assets/#{music}")
      end
    end
  end

  describe "admin authorization" do
    test "redirects anonymous users away from music write routes", %{conn: conn} do
      conn = get(conn, ~p"/admin/music_assets/new")

      assert redirected_to(conn) == ~p"/users/log_in"
      assert Phoenix.Flash.get(conn.assigns.flash, :error) =~ "log in"
    end
  end

  defp create_music(_) do
    music = music_fixture()
    %{music: music}
  end
end
