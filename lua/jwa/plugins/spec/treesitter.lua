-- Treesitter: syntax-aware highlighting and parsing.
--
-- build = ":TSUpdate" keeps the compiled parsers current on install/update.
--
-- The runtimepath line below is load-bearing. On nvim-treesitter's `main`
-- branch the query files (highlights / injections / folds) ship under the
-- plugin's own `runtime/queries/` directory, which is NOT on the
-- runtimepath by default. With no queries on the runtimepath,
-- vim.treesitter.start() attaches a highlighter that paints nothing, and
-- every buffer silently falls back to Neovim's slow regex `syntax` engine.
-- Prepending `<plugin>/runtime` exposes the bundled queries so treesitter
-- highlighting actually runs. `plugin.dir` is the install path lazy.nvim
-- passes into the config function.
return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	config = function(plugin)
		vim.opt.runtimepath:prepend(plugin.dir .. "/runtime")

		require("nvim-treesitter").setup()

		-- --- Fresh-machine parser provisioning (2026-08-17) -------------
		-- The main branch has no `ensure_installed` option; without this
		-- block a fresh clone has only Neovim's bundled parsers (lua, c,
		-- markdown, vimdoc, ...) and every other language silently falls
		-- back to regex highlighting - taking the textobjects and
		-- rainbow-delimiters layers down with it - until someone hand-runs
		-- :TSInstall per language. This closes that gap: compare the list
		-- below against get_installed() and asynchronously install only
		-- what is missing. On a provisioned machine the diff is empty and
		-- this costs one table scan.
		--
		-- The list = the languages this config actually supports (the
		-- SERVERS table in lsp/init.lua, the language plugins, the lisp
		-- cluster) plus nvim's own core parsers kept current. To add one:
		-- append the name; valid names come from
		-- require("nvim-treesitter").get_available().
		--
		-- Parsers install asynchronously; buffers opened before a parser
		-- lands need :e (or a restart) to pick up highlighting - the
		-- FileType autocmd below only fires on buffer load.
		local ensure = {
			-- core (bundled with nvim, kept updatable)
			"lua", "vim", "vimdoc", "query", "c", "cpp",
			"markdown", "markdown_inline", "regex", "diff",
			-- primary languages
			"rust", "ocaml", "ocaml_interface", "menhir", "ocamllex",
			"clojure", "fennel", "scheme", "racket", "commonlisp",
			"elixir", "heex", "erlang", "haskell",
			"go", "gomod", "gosum", "gowork",
			"python", "requirements", "pymanifest",
			-- web / config / the rest of SERVERS
			"javascript", "typescript", "vue", "html", "css",
			"json", "yaml", "toml", "bash", "dockerfile",
			"proto", "make", "perl", "fortran",
			"java", "cmake",
			-- C# and Blazor. `razor` parses the .razor / .cshtml mix of
			-- markup and C#; both are needed for a Blazor component to
			-- highlight all the way through.
			"c_sharp", "razor",
			-- Hardware description: SystemVerilog is what verible serves.
			"systemverilog", "vhdl",
			-- More languages. tsx is .tsx under tsgo; the rest have no
			-- server here and are for highlighting alone.
			"tsx", "latex", "bibtex", "sql", "xml", "nix", "zig", "kotlin",
			"ruby", "php", "typst", "elm", "gnuplot", "kitty",
			"editorconfig", "awk", "ada", "agda", "angular", "apex",
			"arduino", "nasm", "nginx",
			-- Filetype asm only: *.s files end up as the `arm` filetype and
			-- keep arm-syntax-vim's colours (see the FileType autocmd below).
			"asm",
			-- Injected into other languages rather than opened on their own:
			-- comment marks TODO / FIXME / NOTE inside any language's
			-- comments, the *doc parsers the tags in doc comments, luap
			-- Lua patterns and printf format strings.
			"comment", "luadoc", "jsdoc", "javadoc", "phpdoc", "doxygen",
			"luap", "printf",
			-- Git's own files: the commit message and rebase list git opens
			-- in $EDITOR, plus .gitignore, .gitattributes and git config.
			"gitcommit", "git_rebase", "gitignore", "gitattributes", "git_config",
		}
		-- On top of the list, every parser nvim-treesitter still maintains:
		-- tiers 1 and 2, `stable` (updates follow semver releases) and
		-- `unstable` (updates follow HEAD). `unstable` is about how updates
		-- arrive, not about the parser misbehaving, and nearly every
		-- language lives there - lua and rust among them. Left out is
		-- `unmaintained`, which gets no updates at all. The list above
		-- still earns its place: it is what this config relies on, and it
		-- stays installed even if one of its languages drops a tier.
		for tier = 1, 2 do
			vim.list_extend(ensure, require("nvim-treesitter").get_available(tier))
		end
		local installed = {}
		for _, lang in ipairs(require("nvim-treesitter").get_installed()) do
			installed[lang] = true
		end
		-- The tiers repeat most of the list, so each name is queued once.
		local missing, queued = {}, {}
		for _, lang in ipairs(ensure) do
			if not installed[lang] and not queued[lang] then
				queued[lang] = true
				missing[#missing + 1] = lang
			end
		end
		if #missing > 0 then
			vim.notify(
				"treesitter: installing " .. #missing .. " missing parsers in the background",
				vim.log.levels.INFO
			)
			require("nvim-treesitter").install(missing)
		end

		-- Start treesitter highlighting on every buffer whose filetype
		-- has a parser available (pcall: filetypes without one are
		-- skipped silently).
		--
		-- A filetype without a parser also stops the highlighter of the
		-- filetype it replaced. *.s is detected as asm first and only then
		-- set to arm (lua/jwa/init.lua); without the stop, the asm
		-- highlighter stayed attached and kept regex syntax switched off,
		-- so arm-syntax-vim never drew. stop() puts the regex syntax back.
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "*",
			callback = function(ev)
				if not pcall(vim.treesitter.start, ev.buf) and vim.treesitter.highlighter.active[ev.buf] then
					vim.treesitter.stop(ev.buf)
				end
			end,
		})
	end,
}
