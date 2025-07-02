class ActiveUserGuard < Clearance::SignInGuard
  # #call must *return* (not just run) #failure, #success, or #next_guard for Clearance to work correctly.
  def call
    # Only handle failure for a deactivated account ...
    return failure("Your account has been de-activated.") if deactivated?

    # ... and defer to the default Clearance behaviour for everything else (both good and bad credentials)
    next_guard
  end

  def deactivated?
    # The very specific failure message of this guard should only be seen if good credentials were provided BUT the user
    # has been de-activated.
    signed_in? && !current_user.active
  end
end
