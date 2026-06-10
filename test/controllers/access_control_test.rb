require "test_helper"

class AccessControlTest < ActionDispatch::IntegrationTest
  setup do
    @bait = Bait.create!(name: "Map Test Spinner", category: "Spinner", image: "bucktail.png")
  end

  test "public pages are reachable signed out" do
    [root_path, baits_path, bait_path(@bait), "/signin", new_session_path, "/signup", new_user_path].each do |path|
      get path

      assert_response :success, "expected #{path} to be public"
    end
  end

  test "member-only pages redirect to sign-in when signed out" do
    [activity_path, fish_catches_path, tackle_box_items_path, users_path].each do |path|
      get path

      assert_redirected_to new_session_path, "expected #{path} to require sign-in"
    end
  end
end
