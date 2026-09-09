defmodule ScottRadcliffGuitar.ReleaseTest do
  use ScottRadcliffGuitar.DataCase, async: false

  alias ScottRadcliffGuitar.{Accounts, Release}

  setup do
    original = Map.new(~w(ADMIN_EMAIL ADMIN_PASSWORD), &{&1, System.get_env(&1)})
    System.put_env("ADMIN_EMAIL", "release-admin@example.test")
    System.put_env("ADMIN_PASSWORD", "a-valid-bootstrap-password")

    on_exit(fn ->
      Enum.each(original, fn
        {key, nil} -> System.delete_env(key)
        {key, value} -> System.put_env(key, value)
      end)
    end)
  end

  test "bootstrap creates a confirmed administrator and preserves its password on rerun" do
    assert :ok = Release.bootstrap_admin()
    admin = Accounts.get_user_by_email("release-admin@example.test")
    assert admin.role == :admin
    assert admin.confirmed_at

    System.put_env("ADMIN_PASSWORD", "a-different-valid-password")
    assert :ok = Release.bootstrap_admin()
    assert Accounts.get_user_by_email(admin.email).hashed_password == admin.hashed_password
  end

  test "bootstrap rejects invalid input without including credentials in the error" do
    System.put_env("ADMIN_PASSWORD", "short")

    assert_raise RuntimeError,
                 "Administrator bootstrap failed; check ADMIN_EMAIL and ADMIN_PASSWORD",
                 fn ->
                   Release.bootstrap_admin()
                 end
  end
end
