require "application_system_test_case"

class StudentJourneyTest < ApplicationSystemTestCase
  test "student verifies signs in publishes an image interacts edits and deletes through the browser" do
    visit signup_path
    fill_in "Name", with: "Browser Student"
    fill_in "University email", with: "browser@boisestate.edu"
    fill_in "Password (at least 12 characters)", with: "browser test password"
    fill_in "Password confirmation", with: "browser test password"
    click_button "Create account"
    assert_current_path login_path
    student = User.find_by!(email: "browser@boisestate.edu")
    assert_not student.verified?
    # Email transport is isolated in tests; follow the same signed confirmation link.
    visit verification_path(token: student.generate_token_for(:email_verification))
    click_button "Verify email"
    assert_text "Email verified."
    within "form[action='#{login_path}']" do
      fill_in "University email", with: student.email
      fill_in "Password", with: "browser test password"
      click_button "Log in"
    end
    assert_button "Log out"
    click_link "Create Post"
    fill_in "Title", with: "Browser campus meetup"
    fill_in "Description", with: "Meet outside the library."
    select "Events", from: "Category"
    attach_file "Image (optional)", file_fixture("campus.png")
    click_button "Create post"
    assert_text "Post created."
    assert_selector "h1", text: "Browser campus meetup"
    assert_selector "img.post-detail-image"
    assert page.evaluate_script("document.querySelector('img.post-detail-image').complete && document.querySelector('img.post-detail-image').naturalWidth > 0")
    click_button "Like", exact: true
    assert_button "Unlike"
    click_button "Save post"
    assert_button "Unsave"
    fill_in "Add a comment", with: "See you there!"
    click_button "Post comment"
    assert_selector ".comment-body", text: "See you there!"
    click_link "Saved", exact: true
    assert_selector ".post-card", text: "Browser campus meetup"
    click_link "Browser campus meetup"
    click_button "Unsave"
    assert_button "Save post"
    click_button "Unlike"
    assert_selector ".like-count", text: "0 likes"
    click_link "Edit post"
    fill_in "Title", with: "Updated browser meetup"
    click_button "Save changes"
    assert_selector "h1", text: "Updated browser meetup"
    assert_selector "img.post-detail-image"
    click_link "Posts", exact: true
    fill_in "Search campus posts", with: "Updated browser"
    click_button "Search"
    click_link "Events", exact: true
    assert_selector ".post-card", count: 1
    click_link "Updated browser meetup"
    dismiss_confirm { click_button "Delete post" }
    assert_selector "h1", text: "Updated browser meetup"
    accept_confirm { click_button "Delete post" }
    assert_text "Post deleted."
    assert_no_selector ".post-card"
    click_button "Log out"
    assert_link "Log in", exact: true
  end
end
