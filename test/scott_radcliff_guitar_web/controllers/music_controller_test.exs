defmodule ScottRadcliffGuitarWeb.MusicControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase

  import ScottRadcliffGuitar.MusicAssetsFixtures

  @create_attrs %{title: "some title", url: "some url"}
  @update_attrs %{title: "some updated title", url: "some updated url"}
  @invalid_attrs %{title: nil, url: nil}

  describe "index" do
    test "lists all music_assets", %{conn: conn} do
      conn = get(conn, ~p"/music_assets")
      assert html_response(conn, 200) =~ "Listing Music assets"
    end
  end

  describe "new music" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/music_assets/new")
      assert html_response(conn, 200) =~ "New Music"
    end
  end

  describe "create music" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/music_assets", music: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/music_assets/#{id}"

      conn = get(conn, ~p"/music_assets/#{id}")
      assert html_response(conn, 200) =~ "Music #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/music_assets", music: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Music"
    end
  end

  describe "edit music" do
    setup [:create_music]

    test "renders form for editing chosen music", %{conn: conn, music: music} do
      conn = get(conn, ~p"/music_assets/#{music}/edit")
      assert html_response(conn, 200) =~ "Edit Music"
    end
  end

  describe "update music" do
    setup [:create_music]

    test "redirects when data is valid", %{conn: conn, music: music} do
      conn = put(conn, ~p"/music_assets/#{music}", music: @update_attrs)
      assert redirected_to(conn) == ~p"/music_assets/#{music}"

      conn = get(conn, ~p"/music_assets/#{music}")
      assert html_response(conn, 200) =~ "some updated title"
    end

    test "renders errors when data is invalid", %{conn: conn, music: music} do
      conn = put(conn, ~p"/music_assets/#{music}", music: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Music"
    end
  end

  describe "delete music" do
    setup [:create_music]

    test "deletes chosen music", %{conn: conn, music: music} do
      conn = delete(conn, ~p"/music_assets/#{music}")
      assert redirected_to(conn) == ~p"/music_assets"

      assert_error_sent 404, fn ->
        get(conn, ~p"/music_assets/#{music}")
      end
    end
  end

  defp create_music(_) do
    music = music_fixture()
    %{music: music}
  end
end
