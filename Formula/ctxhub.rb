class Ctxhub < Formula
  desc "cox: git-like labels, verified summaries and an MCP server for AI agent work context"
  homepage "https://pypi.org/project/ctxhub/"
  url "https://files.pythonhosted.org/packages/19/06/53ccd74fa77e0797b870f767634644a52e90ef94d8fc4e15761317f92820/ctxhub-0.1.0.tar.gz"
  sha256 "87c248289c19573709420447ffb31c90907ac8d7023487b55366f44555519ad1"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "python@3.12"

  def install
    # Pure Python with no runtime dependencies: install the modules as-is and wrap the entry points.
    libexec.install "cox", "cox_server"
    # A minimal dist-info so `cox --version` reads the real version via importlib.metadata.
    (libexec/"ctxhub-#{version}.dist-info/METADATA").write "Metadata-Version: 2.1\nName: ctxhub\nVersion: #{version}\n"
    python = Formula["python@3.12"].opt_bin/"python3.12"
    { "cox" => "cox.cli", "cox-server" => "cox_server.cli" }.each do |name, mod|
      (bin/name).write <<~SH
        #!/bin/bash
        export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
        exec "#{python}" -c "import sys; from #{mod} import main; sys.exit(main())" "$@"
      SH
    end
  end

  test do
    assert_match "cox #{version}", shell_output("#{bin}/cox --version")
    assert_match "no .cox directory found", shell_output("#{bin}/cox status 2>&1", 3)
  end
end
