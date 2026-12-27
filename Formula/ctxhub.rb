class Ctxhub < Formula
  desc "cox: git-like labels, verified summaries and an MCP server for AI agent work context"
  homepage "https://pypi.org/project/ctxhub/"
  url "https://files.pythonhosted.org/packages/d6/f3/36a199607c0d337f0723269e80839aa701a44db23f80a99bd2f92d88737d/ctxhub-0.1.4.tar.gz"
  sha256 "e6d945d3021473cefdb11ca6864203cfec7016741519961afa3e413c9fd39567"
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
