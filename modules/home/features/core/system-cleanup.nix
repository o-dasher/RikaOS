{
  systemd.user.tmpfiles.rules = [
    # Recursively clean stale files in ~/.cache older than 16 days
    "e %h/.cache - - - 16d -"
  ];
}
