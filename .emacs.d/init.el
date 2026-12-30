;;; init.el --- srq's Emacs configuration  -*- lexical-binding: t; -*-

;;; Commentary:
;;
;; Single-file configuration.
;;
;; Install packages:
;; M-x package-install-selected-packages, restart Emacs.

;;; Code:

(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
	  (lambda ()
	    (setq gc-cons-threshold (* 16 1024 1024))))

;;; enhance
(setq-default indent-tabs-mode nil)
(recentf-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(global-auto-revert-mode 1)
(global-so-long-mode 1)
;; (global-completion-preview-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(winner-mode 1)
(fido-mode 1)
(prefer-coding-system 'utf-8)
;; (add-hook 'prog-mode-hook #'display-line-numbers-mode)

(setq uniquify-buffer-name-style 'reverse
      visible-bell t
      inhibit-startup-screen t
      scroll-preserve-screen-position t
      scroll-margin 3
      scroll-conservatively 97
      track-eol t
      
      enable-recursive-minibuffers t
      redisplay-skip-fontification-on-input t
      help-window-select t
      isearch-lazy-count t
      dired-dwim-target t
      dired-kill-when-opening-new-dired-buffer t
      set-mark-command-repeat-pop t
      save-interprogram-paste-before-kill t
      kill-do-not-save-duplicates t
      frame-inhibit-implied-resize t
      package-quickstart t
      
      jit-lock-defer-time 0.05
      tab-always-indent 'complete
      show-paren-context-when-offscreen 'overlay
      compilation-scroll-output 'first-error

      backup-directory-alist
      `(("." . ,(expand-file-name "~/.local/state/emacs/backup/")))
      auto-save-file-name-transforms `((".*" ,temporary-file-directory t))
      )

(when (eq system-type 'windows-nt)
  (setq inhibit-compacting-font-caches t))

(with-eval-after-load 'dired (require 'dired-x))

(require 'misc)
(setq duplicate-line-final-position 1)
(global-set-key (kbd "C-c d") #'duplicate-dwim)

(global-set-key (kbd "C-x C-b") #'ibuffer)

(with-eval-after-load 'flymake
  (define-key flymake-mode-map (kbd "M-n") #'flymake-goto-next-error)
  (define-key flymake-mode-map (kbd "M-p") #'flymake-goto-prev-error))

;;; ispell/flyspell
(with-eval-after-load 'ispell
  (setq ispell-program-name (or (executable-find "aspell") (executable-find "hunspell")
                                ispell-program-name)
        ispell-dictionary "en_US"))
(global-set-key (kbd "C-c s t") #'flyspell-mode)
(global-set-key (kbd "C-c s p") #'flyspell-prog-mode)

;;; theme
(defun ctheme ()
  "change theme."
  (interactive)
  (deftheme dark)
  (custom-theme-set-faces 'dark '(default ((((type graphic))
                                               :foreground "wheat"
                                               :background "gray12"))))
  (if (custom-theme-enabled-p 'dark) (disable-theme 'dark) (enable-theme 'dark)))
(global-set-key (kbd "C-c c t") #'ctheme)

;;;; text mode
(add-hook 'text-mode-hook
          (lambda ()
            (face-remap-add-relative 'default :family "unifont")))
;;;;; org
(add-hook 'org-mode-hook
          (lambda ()
            (face-remap-add-relative 'org-block :family "juliamono")
            (face-remap-add-relative 'org-code :family "juliamono")))

;;; custom
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)

;; Autoremove final white spaces on save
(add-hook 'local-write-file-hooks
          (lambda ()
            (delete-trailing-whitespace)
            nil))

;;; package
(with-eval-after-load 'package
  (add-to-list 'package-archives
               ;; '("nongnu" . "https://elpa.nongnu.org/packages/")
               '("melpa" . "https://melpa.org/packages/"))
  (setq package-archive-priorities '(("gnu" . 30) ("nongnu" . 20) ("melpa" . 10)))
  ;; (package-initialize)

  ;; (unless (package-installed-p 'use-package)
  ;;   (package-refresh-contents)
  ;;   (package-install 'use-package))

  (setq package-selected-packages
        (delete-dups
         (append package-selected-packages
                 '(magit paredit envrc ;; yasnippet hyperbole
                         web-mode
                         sly           ;; Common Lisp
                         racket-mode  geiser-chez ;; Scheme
                         clojure-mode cider  ;; Clojure
                         haskell-mode             ;; Haskell
                         ;; scala-mode sbt-mode jarchive ;; Scala
                         j-mode bqn-mode ;; J, BQN
                         proof-general   ;; Coq
                         go-mode               ;; Go
                         ;; rustic ;; rust-mode   ;; Rust
                         )))))

;;; eglot
(setq eglot-autoshutdown t
      eglot-extend-to-xref t
      read-process-output-max (* 1024 1024))
(setq-default eglot-workspace-configuration
              '(:haskell (:plugin (:stan (:globalOn :json-false)) :formattingProvider "fourmolu")
                :gopls (:staticcheck t :matcher "CaseSensitive")))
(setq project-vc-extra-root-markers '("go.mod" "build.sbt" "deps.edn" "project.clj"))

;;; python
;; (setq python-shell-interpreter "ipython3"
;;       python-shell-interpreter-args "--simple-prompt")

;;; ruby
;; (load "ruby-ts-mode")
;; (add-to-list 'major-mode-remap-alist '(ruby-mode . ruby-ts-mode))
;; (add-to-list 'auto-mode-alist
;;              (cons (concat "\\(?:\\.\\(?:"
;;                            "rbw?\\|ru\\|rake\\|thor\\|axlsx"
;;                            "\\|jbuilder\\|rabl\\|gemspec\\|podspec"
;;                            "\\)"
;;                            "\\|/"
;;                            "\\(?:Gem\\|Rake\\|Cap\\|Thor"
;;                            "\\|Puppet\\|Berks\\|Brew\\|Fast"
;;                            "\\|Vagrant\\|Guard\\|Pod\\)file"
;;                            "\\)\\'")
;;                    'ruby-ts-mode))

;;; verilog
(autoload 'verilog-mode "verilog-mode" "Verilog mode" t )
(add-to-list 'auto-mode-alist '("\\.[ds]?va?h?\\'" . verilog-mode))

;;;; User customization for Verilog mode
(setq verilog-indent-level             3
      verilog-indent-level-module      3
      verilog-indent-level-declaration 3
      verilog-indent-level-behavioral  3
      verilog-indent-level-directive   1
      verilog-case-indent              2
      verilog-auto-newline             t
      verilog-auto-indent-on-newline   t
      verilog-tab-always-indent        t
      verilog-auto-endcomments         t
      verilog-minimum-comment-distance 40
      verilog-indent-begin-after-if    t
      verilog-auto-lineup              'declarations
      verilog-linter                   "my_lint_shell_command"
      )

;;; Yasnippet
(when (fboundp 'yas-minor-mode)
  (add-hook 'c-mode-hook #'yas-minor-mode)
  (add-hook 'python-mode-hook #'yas-minor-mode))

;;; Magit
(setq magit-define-global-key-bindings 'recommended)
(with-eval-after-load 'magit (setq magit-diff-refine-hunk t))

;;; Envrc
(when (fboundp 'envrc-global-mode)
  (add-hook 'after-init-hook #'envrc-global-mode))
(with-eval-after-load 'envrc (define-key envrc-mode-map (kbd "C-c e") 'envrc-command-map))

;;; Paredit
(when (fboundp 'enable-paredit-mode)
  (dolist (hook '(lisp-mode-hook
                  emacs-lisp-mode-hook
                  scheme-mode-hook racket-mode-hook))
    (add-hook hook #'enable-paredit-mode)))
(with-eval-after-load 'paredit (eldoc-add-command 'paredit-backward-delete
                                                  'paredit-close-round))

;;; Hyperbole
(setq hsys-org-enable-smart-keys t)
(add-hook 'hyperbole-mode-hook (lambda () (when hyperbole-mode (hywiki-mode :all))))
(global-set-key (kbd "C-h h") #'hyperbole)

;; Web PHP
;; (require 'web-mode)
(add-to-list 'auto-mode-alist '("\\.php\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.phtml\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.tpl\\.php\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.[agj]sp\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.as[cp]x\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.erb\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.mustache\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.djhtml\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.html?\\'" . web-mode))
;; (add-to-list 'auto-mode-alist '("\\.php\\'" . php-mode))
;; (add-to-list 'auto-mode-alist '("\\.blade\\.php\\'" . web-mode))
;; (add-to-list 'auto-mode-alist '("/\\(views\\|html\\|templates\\)/.*\\.php\\'" . web-mode))

(defun my-web-mode-hook ()
  "Hooks for Web mode."
  (setq web-mode-markup-indent-offset 2)
  (setq web-mode-css-indent-offset 2)
  (setq web-mode-code-indent-offset 2)
  (setq web-mode-style-padding 1)
  (setq web-mode-script-padding 1)
  (setq web-mode-block-padding 0)
  (setq web-mode-comment-style 2)
  (setq web-mode-enable-auto-pairing t)
  (setq web-mode-enable-css-colorization t)
  (setq web-mode-enable-block-face t)
  (setq web-mode-enable-part-face t)
  (setq web-mode-enable-comment-interpolation t)
  (setq web-mode-enable-heredoc-fontification t)
  (setq web-mode-enable-current-element-highlight t)
  (setq web-mode-enable-current-column-highlight t)
  (setq web-mode-extra-constants '(("php" . ("CONS \"CONS2\""))))
  (setq web-mode-extra-snippets
        '(("erb" . (("toto" . "<% toto | %>\n\n<% end %>")))
          ("php" . (("dowhile" . "<?php do { ?>\n\n<?php } while (|); ?>")
                    ("debug" . "<?php error_log(__LINE__); ?>")))))
  (setq web-mode-extra-auto-pairs
        '(("erb"  . (("beg" "end")))
          ("php"  . (("beg" "end")
                     ("beg" "end")))))
  (setq web-mode-engines-alist
        '(("php"    . "\\.phtml\\'")
          ("blade"  . "\\.blade\\."))))
(add-hook 'web-mode-hook  'my-web-mode-hook)

;;; Common Lisp
(setq sly-auto-select-connection 'always
      ;; sly-kill-without-query-p t
      sly-description-autofocus t
      sly-net-coding-system 'utf-8-unix)
(with-eval-after-load 'sly
  (setq sly-lisp-implementations
        (let (impls)
          (dolist (spec '((sbcl "sbcl" "--dynamic-space-size" "2048")
                          (ccl "ccl")
                          (acl "acl")
                          (clisp "clisp")))
            (let ((path (executable-find (cadr spec))))
              (when path
                (push `(,(car spec) (,path ,@(cddr spec))) impls))))
          (nreverse impls))))
(add-to-list 'auto-mode-alist '("\\.cl\\'" . lisp-mode))

;;; Scheme
(when (executable-find "racket")
  (add-to-list 'auto-mode-alist '("\\.scrbl\\'" . racket-hash-lang-mode))
  (add-hook 'racket-mode-hook #'racket-xp-mode))

(setq geiser-default-implementation 'chez)

;;; Clojure
(dolist (hook '(clojure-mode-hook cider-repl-mode-hook))
  (dolist (fn '(subword-mode enable-paredit-mode rainbow-delimiters-mode))
    (when (fboundp fn) (add-hook hook fn))))

;;; Haskell
(setq haskell-process-suggest-remove-import-lines t
      haskell-process-auto-import-loaded-modules t
      haskell-mode-stylish-haskell-path "fourmolu")

(add-hook 'haskell-mode-hook
          (lambda ()
            (interactive-haskell-mode)
            (haskell-decl-scan-mode 1)
            (subword-mode 1)
            (when (string-suffix-p ".hs" (or buffer-file-name ""))
              (setq-local haskell-stylish-on-save t
                          haskell-mode-stylish-haskell-args (list "-q" "--stdin-input-file" buffer-file-name)))))

(with-eval-after-load 'haskell
  (define-key interactive-haskell-mode-map (kbd "M-.")
              '(menu-item "" haskell-mode-jump-to-def-or-tag
                          :filter (lambda (c) (unless (bound-and-true-p eglot--managed-mode) c)))))

(with-eval-after-load 'haskell-cabal
  (define-key haskell-cabal-mode-map (kbd "C-c C-c") #'haskell-process-cabal-build)
  (define-key haskell-cabal-mode-map (kbd "C-c c") #'haskell-process-cabal)
  (define-key haskell-cabal-mode-map (kbd "C-`") #'haskell-interactive-bring))

;;; Scala
;; JAVA_HOME (JDK 11/17); coursier install metals (or bootstrap metals-emacs)
(add-to-list 'interpreter-mode-alist '("scala" . scala-mode))
(with-eval-after-load 'sbt-mode
  (substitute-key-definition 'minibuffer-complete-word 'self-insert-command minibuffer-local-completion-map))
(when (locate-library "jarchive") (jarchive-mode 1))
(add-hook 'scala-mode-hook
          (lambda () (add-hook 'before-save-hook
                               (lambda () (when (bound-and-true-p eglot--managed-mode) (eglot-format-buffer)))
                               nil t)))

;;; J
(with-eval-after-load 'j-console
  (unless j-console-cmd
    (catch 'found
      (dolist (g '("~/j9*/jconsole.sh" "~/j9*/bin/jconsole" "/Applications/j9*/bin/jconsole"))
        (dolist (f (reverse (file-expand-wildcards g t)))
          (when (file-executable-p f) (throw 'found (setq j-console-cmd f))))))))

;;; BQN
(with-eval-after-load 'bqn-mode
  (define-key bqn-mode-map (kbd "C-c C-d") #'bqn-comint-send-dwim)
  (define-key bqn-mode-map (kbd "C-c C-b") #'bqn-comint-send-buffer))

;;; Coq
(setq proof-splash-enable nil
      coq-compile-before-require t)

;;; TypeScript
;; npm i -g typescript typescript-language-server; (typescript, tsx)
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))

;;; Rust
;; no automatic LSP, start with M-x eglot
(setq rustic-lsp-setup-p nil
      rustic-lsp-check-command "clippy"
      rustic-format-trigger 'on-save
      rustic-cargo-use-last-stored-arguments t
      rustic-cargo-populate-package-name t)

;;; Go
;; go install golang.org/x/tools/gopls@latest, golang.org/x/tools/cmd/goimports@latest
(setq gofmt-command "goimports")
(add-hook 'go-mode-hook (lambda () (add-hook 'before-save-hook #'gofmt-before-save nil t)))

;;; ------------------ third-party ----------------- ;;;

;;; Ocaml
;; switch projects outside emacs using direnv, then restart emacs
(let* ((prefix (getenv "OPAM_SWITCH_PREFIX"))
       (share (if prefix
                  (expand-file-name "share" prefix)
                (ignore-errors (car (process-lines "opam" "var" "share")))))
       (site-lisp (and share (expand-file-name "emacs/site-lisp" share))))
  (when (and site-lisp (file-directory-p site-lisp))
    (add-to-list 'load-path site-lisp)))

(autoload 'tuareg-mode "tuareg" nil t)
(autoload 'tuareg-menhir-mode "tuareg-menhir" nil t)
(add-to-list 'auto-mode-alist '("\\.ml[il]?\\'" . tuareg-mode))
(add-to-list 'auto-mode-alist '("\\.mly\\'" . tuareg-menhir-mode))

;;;; optional tools from opam
(dolist (spec '(;; ("ocp-indent" . ocp-setup-indent)
                ;; ("ocp-index" . ocp-index-mode)
                ("merlin" . merlin-mode)
                ("utop" . utop-minor-mode)))
  (when (locate-library (car spec))
    (autoload (cdr spec) (car spec) nil t)
    (add-hook 'tuareg-mode-hook (cdr spec) t)))
;; (setq utop-command "opam exec -- dune utop . -- -emacs")

(when (locate-library "ocamlformat")
  (autoload 'ocamlformat "ocamlformat" nil t)
  (autoload 'ocamlformat-before-save "ocamlformat" nil t)
  (add-hook 'tuareg-mode-hook
            (lambda () (when (string-match-p "\\.mli?\\'" (or buffer-file-name ""))
                         (add-hook 'before-save-hook #'ocamlformat-before-save nil t)))))

;;; Agda
(defun load-agda2-mode ()
  "Load Agda Emacs mode if needed, then enable `agda2-mode'."
  (interactive)
  (unless (fboundp 'agda2-mode)
    (load-file (let ((coding-system-for-read 'utf-8))
                 (car (condition-case nil
                          (process-lines "agda" "--emacs-mode" "locate")
                        (error (process-lines "agda-mode" "locate"))))))
    (setq agda2-highlight-level 'interactive))
  (agda2-mode))

(add-to-list 'auto-mode-alist
             '("\\.\\(?:agda\\|lagda\\(?:\\.\\(?:md\\|org\\|rst\\|tex\\|typ\\|tree\\)\\)?\\)\\'" . load-agda2-mode))

(add-hook 'load-agda2-mode-hook
          (lambda ()
            (face-remap-add-relative 'default :family "juliamono")))

;;; Cweb https://github.com/ascherer/cweb
;; (add-to-list 'load-path (expand-file-name "site-lisp/cweb"
;;                                           user-emacs-directory))
;; (autoload 'cweb-mode "cweb" "CWEB mode." t)
;; (add-to-list 'auto-mode-alist '("\\.w\\'" . cweb-mode))
;; (add-to-list 'auto-mode-alist '("\\.ch\\'" . cweb-mode))

(provide 'init)
;;; init.el ends here
