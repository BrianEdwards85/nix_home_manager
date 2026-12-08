{ ... }:
{
  flake.modules.homeManager.dev =
    # Development tools
    { pkgs, ... }:

    {
      home.packages = with pkgs; [
        cairo # 2D graphics library with support for multiple output devices
        cairosvg # SVG converter based on Cairo
        dolt # Relational database with version control and CLI a-la Git
        gh # GitHub CLI tool
        httpie # Command line HTTP client whose goal is to make CLI human-friendly
        #    jdt-language-server         # Java language server for IDE features
        jq # Lightweight and flexible command-line JSON processor
        jqp # TUI playground to experiment with jq
        lazydocker # Terminal UI for Docker management
        lazysql # Simple TUI for MySQL/MariaDB databases
        lua-language-server # Lua language server for IDE features
        nixfmt-tree # Nix code formatter (treefmt compatible)
        prettier # Code formatter
        rainfrog # Database management TUI for Postgres
        rustup # Rust toolchain installer and manager
        sops # Edit and encrypt secrets files (see secrets/ and .sops.yaml)
        ssh-to-age # Convert an SSH host key to the age key sops encrypts to
        age # Modern encryption tool with small explicit keys
        uv # Extremely fast Python package installer and resolver, written in Rust
      ];
    };
}
