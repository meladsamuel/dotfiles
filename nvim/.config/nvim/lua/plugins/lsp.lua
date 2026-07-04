return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        intelephense = {
          settings = {
            intelephense = {
              stubs = {
                "wordpress",
                "woocommerce",
                "php",
                "json",
                "curl",
                "date",
                "dom",
                "file",
                "filter",
                "ftp",
                "hash",
                "iconv",
                "imap",
                "intl",
                "mbstring",
                "openssl",
                "pcre",
                "pdo",
                "simplexml",
                "sockets",
                "sodium",
                "standard",
                "superglobals",
                "tokenizer",
                "xml",
                "zlib",
              },
            },
          },
        },
      },
    },
  },
}
