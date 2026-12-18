# Use the application's own password validation and hashing. Only the stable
# account ID goes back to the wrapper. Never take over a different account.
password = STDIN.read.strip
raise "No password supplied" if password.empty?
owner_id = ENV["STARTOS_OWNER"]
User.transaction do
  owner = if owner_id
    User.find(Integer(owner_id))
  elsif User.none?
    user = User.create!(username: "librarian", email: "librarian@manyfold.invalid",
      password: password, password_confirmation: password, approved: true)
    user.add_role(:administrator)
    user
  else
    # A dropped action response can leave a complete first install to recover.
    User.find_by!(username: "librarian", email: "librarian@manyfold.invalid")
  end
  raise "Original administrator unavailable" unless owner.is_administrator? && !owner.first_use?
  unless owner_id.nil? && owner.valid_password?(password)
    owner.update!(password: password, password_confirmation: password,
      reset_password_token: nil, reset_password_sent_at: nil)
    owner.unlock_access! if owner.access_locked?
  end
  if owner_id.nil? && Library.none?
    Library.create!(name: "Models", path: "/models", storage_service: "filesystem").make_default
  end
  raise "Password change failed" unless owner.reload.valid_password?(password)
  puts "STARTOS_OWNER=#{JSON.generate([owner.id, owner.email])}"
end
