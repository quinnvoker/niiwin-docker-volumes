require "English"

def abort_if_no_op_cmd
  abort <<~ERROR unless which("op")
    You need the 1Password CLI app, but it does not appear to be installed; Install
    it and sign in (https://support.1password.com/command-line-getting-started/),
    then try again.
  ERROR
end

def signin_token
  return @signin_token if @signin_token

  @signin_token = IO.popen(["op", "signin", "animikii", "--raw"], err: :out, &:read).chomp
  abort "Could not sign in to 1Password. Please try again." unless $CHILD_STATUS.success?

  @signin_token
end

# Cross-platform way of finding an executable in the $PATH.
#
#   which("ruby") #=> /usr/bin/ruby
#   https://stackoverflow.com/questions/2108727/which-in-ruby-checking-if-program-exists-in-path-from-ruby
def which(cmd)
  exts = ENV["PATHEXT"] ? ENV["PATHEXT"].split(";") : [""]
  ENV["PATH"].split(File::PATH_SEPARATOR).each do |path|
    exts.each do |ext|
      exe = File.join(path, "#{cmd}#{ext}")
      return exe if File.executable?(exe) && !File.directory?(exe)
    end
  end
  nil
end

namespace :akii do
  namespace :master_key do
    op_file_path = Rails.root.join("config/1Password.json")
    key_file_path = Rails.root.join("config/master.key")
    op_doc_title = "Rails Master Key: Helloapp"

    desc "Upload config/master.key to Animikii's Devops vault"
    task upload: :environment do
      abort_if_no_op_cmd
      abort "#{op_file_path} already exists and would be overwritten by this operation; aborting" if test("e", op_file_path)
      abort "#{key_file_path} does not exist, so nothing to upload; aborting" unless test("e", key_file_path)

      env = {"OP_SESSION_animikii" => signin_token}

      IO.popen(env, ["op", "get", "document", op_doc_title], err: "/dev/null", &:read)
      abort "A document named '#{op_doc_title}' already exists; aborting" if $CHILD_STATUS.success?

      File.open(op_file_path, "w+") do |f|
        f.write IO.popen(
                  env,
                  ["op", "create", "document", key_file_path.to_s, "--title", op_doc_title, "--vault", "Devops"],
                  &:read
                )
      end
      puts "config/master.key uploaded to 1Password as '#{op_doc_title}' in the Devops vault"
      puts "Add config/1Password.json to version control."
    end

    desc "Download the master key for this project from Animikii's Devops vault"
    task download: :environment do
      abort_if_no_op_cmd
      abort "#{key_file_path} already exists. Nothing to do." if test("e", key_file_path)
      abort "#{op_file_path} does not exist. Don't know how to fetch master key." unless test("e", op_file_path)

      env = {"OP_SESSION_animikii" => signin_token}

      op_uuid = JSON.parse(File.open(op_file_path).read)["uuid"]

      IO.popen(env, ["op", "get", "document", op_uuid, "--output", key_file_path.to_s])
      puts "Successfully downloaded config/master.key from 1Password."
    end
  end
end
