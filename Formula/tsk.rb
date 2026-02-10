# typed: false
# frozen_string_literal: true

# Formula for go-task installed as 'tsk' to avoid conflict with Taskwarrior's 'task'
class Tsk < Formula
  desc "Task runner / simpler Make alternative written in Go (installed as tsk)"
  homepage "https://taskfile.dev"
  version "3.48.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/go-task/task/releases/download/v3.48.0/task_darwin_amd64.tar.gz"
      sha256 "99955cd04179769fc4bfa83ae1c7f6993b20c8af3088cd5ddfe0bd9c1a11099a"
    end
    if Hardware::CPU.arm?
      url "https://github.com/go-task/task/releases/download/v3.48.0/task_darwin_arm64.tar.gz"
      sha256 "9a2727b7b74821e1a0a1fb17c477a7e84b7f1bbc8c3ca3bf47ed9a9557c2b986"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/go-task/task/releases/download/v3.48.0/task_linux_amd64.tar.gz"
      sha256 "f4bfc4eef1b2557b262f3cc0a79976a421885cb7b9e71cfe75568a2ebe4d7ae5"
    end
    if Hardware::CPU.arm? && !Hardware::CPU.is_64_bit?
      url "https://github.com/go-task/task/releases/download/v3.48.0/task_linux_arm.tar.gz"
      sha256 "95a5f44eb296f9ba3ef9105b61d1194101f3eb1ae0d0f917f6ae319fa809acfe"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/go-task/task/releases/download/v3.48.0/task_linux_arm64.tar.gz"
      sha256 "15a54fd45f706ce0f4c679c93cf04e02d72ca7223f157209201a1576008056d6"
    end
  end

  def install
    # Install binary as 'tsk' instead of 'task'
    bin.install "task" => "tsk"

    # Modify bash completion to use 'tsk' instead of 'task'
    inreplace "completion/bash/task.bash", 'TASK_EXE:-task', 'TASK_EXE:-tsk'
    inreplace "completion/bash/task.bash", "function _task()", "function _tsk()"
    inreplace "completion/bash/task.bash", "complete -F _task", "complete -F _tsk"
    bash_completion.install "completion/bash/task.bash" => "tsk"
  end

  test do
    system "#{bin}/tsk", "--version"
  end
end
