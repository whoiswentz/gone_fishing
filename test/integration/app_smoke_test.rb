require "test_helper"

class AppSmokeTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(username: "angler", password: "secret123")
    @bait = Bait.create!(name: "Wooly Bugger", category: "Fly", image: "bucktail.png")
  end

  test "renders the baits index on the root path" do
    get root_url

    assert_response :success
    assert_select "body"
  end

  test "signs in with valid credentials and redirects" do
    post session_url, params: { username: "angler", password: "secret123" }

    assert_redirected_to user_url(@user)
  end

  test "rejects sign in with invalid credentials" do
    post session_url, params: { username: "angler", password: "wrong" }

    assert_response :unprocessable_entity
  end

  test "redirects fish catches index to sign in when signed out" do
    get fish_catches_url

    assert_redirected_to signin_url
  end

  test "renders paginated fish catches index when signed in" do
    7.times do |i|
      @user.fish_catches.create!(
        bait: @bait, species: "Brown Trout", weight: 2.5 + i, length: 14 + i
      )
    end
    post session_url, params: { username: "angler", password: "secret123" }

    get fish_catches_url, params: { per_page: 5 }

    assert_response :success
    get fish_catches_url, params: { per_page: 5, page: 2 }
    assert_response :success
  end
end
