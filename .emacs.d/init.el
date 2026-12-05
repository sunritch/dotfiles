;;; init.el --- Personal Emacs configuration  -*- lexical-binding: t; -*-

;;; Commentary:

;; Single-file configuration for Emacs 29+.

;; Prefer using and extending built-in functionality wherever possible,
;; while minimizing dependencies on third-party packages,
;; and keep the configuration simple and concise.

;; Install packages: M-x package-refresh-contents,
;; M-x package-install-selected-packages, then restart Emacs.

;;; Code:

(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
	  (lambda ()
	    (setq gc-cons-threshold (* 16 1024 1024))))

;;; enhance
(setq-default indent-tabs-mode nil)
(recentf-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)
(global-so-long-mode 1)
;(global-completion-preview-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(winner-mode 1)
(fido-mode 1)
(prefer-coding-system 'utf-8)
;(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(setq uniquify-buffer-name-style 'reverse
      visible-bell t
      inhibit-startup-screen t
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
      )
(when (eq system-type 'windows-nt)
  (setq inhibit-compacting-font-caches t))

(global-set-key (kbd "C-x C-b") #'ibuffer)
(with-eval-after-load 'flymake
  (define-key flymake-mode-map (kbd "M-n") #'flymake-goto-next-error)
  (define-key flymake-mode-map (kbd "M-p") #'flymake-goto-prev-error))
(require 'misc)
(setq duplicate-line-final-position 1)
(global-set-key (kbd "C-c d") #'duplicate-dwim)

(with-eval-after-load 'dired (require 'dired-x))

;;; ispell/flyspell
(with-eval-after-load 'ispell
  (setq ispell-program-name (or (executable-find "aspell") (executable-find "hunspell")
                                ispell-program-name)
        ispell-dictionary "en_US"))
(global-set-key (kbd "C-c s t") #'flyspell-mode)
(global-set-key (kbd "C-c s p") #'flyspell-prog-mode)

;;; theme
(face-spec-set 'default '((((type graphic))
                           :background "grey12"
                           :foreground "wheat"
                           :family "juliamono")))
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

;;; package
(with-eval-after-load 'package
  (add-to-list 'package-archives
               ;'("nongnu" . "https://elpa.nongnu.org/packages/")
               '("melpa" . "https://melpa.org/packages/"))
  ;(package-initialize)
  (setq package-archive-priorities '(("gnu" . 30) ("nongnu" . 20) ("melpa" . 10)))
  (dolist (p '(magit paredit envrc
                     sly                          ;; Common Lisp
                     racket-mode  geiser-chez     ;; Scheme
                     haskell-mode                 ;; Haskell
                     rustic ;rust-mode            ;; Rust
                     j-mode bqn-mode              ;; J, BQN
                     ))
    (add-to-list 'package-selected-packages p)))

;;; eglot
(setq eglot-autoshutdown t
      eglot-extend-to-xref t
      read-process-output-max (* 1024 1024))
(setq-default eglot-workspace-configuration
              '(:haskell (:plugin (:stan (:globalOn :json-false)) :formattingProvider "fourmolu")
                :rust-analyzer (:check (:command "clippy"))))

;;; magit
(with-eval-after-load 'magit (setq magit-diff-refine-hunk t))

;;; envrc
(when (fboundp 'envrc-global-mode)
  (add-hook 'after-init-hook #'envrc-global-mode))
(with-eval-after-load 'envrc (define-key envrc-mode-map (kbd "C-c e") 'envrc-command-map))

;;; paredit
(when (fboundp 'enable-paredit-mode)
  (dolist (hook '(lisp-mode-hook
                  emacs-lisp-mode-hook
                  scheme-mode-hook racket-mode-hook))
    (add-hook hook #'enable-paredit-mode)))
(with-eval-after-load 'paredit (eldoc-add-command 'paredit-backward-delete
                                                  'paredit-close-round))

;;; Scheme
(when (executable-find "racket")
  (add-hook 'racket-mode-hook #'racket-xp-mode))
(setq geiser-default-implementation 'chez)

;;; Common Lisp
(setq sly-auto-select-connection 'always
      ;sly-kill-without-query-p t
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

;;; Rust
; no automatic LSP, start with M-x eglot
(setq rustic-lsp-setup-p nil
      rustic-format-trigger 'on-save
      rustic-cargo-use-last-stored-arguments t)

;;; J
(with-eval-after-load 'j-console
  (unless j-console-cmd
    (catch 'found
      (dolist (g '("~/src/j9*/jconsole.sh" "~/src/j9*/bin/jconsole" "/Applications/j9*/bin/jconsole"))
        (dolist (f (reverse (file-expand-wildcards g t)))
          (when (file-executable-p f) (throw 'found (setq j-console-cmd f))))))))

;;; BQN
(with-eval-after-load 'bqn-mode
  (define-key bqn-mode-map (kbd "C-c C-d") #'bqn-comint-send-dwim)
  (define-key bqn-mode-map (kbd "C-c C-b") #'bqn-comint-send-buffer))

;;; ------------------ third-party ----------------- ;;;

;;; Ocaml
; switch projects outside emacs using direnv, then restart emacs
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
(dolist (spec '(("merlin" . merlin-mode)
                ("utop" . utop-minor-mode)))
  (when (locate-library (car spec))
    (autoload (cdr spec) (car spec) nil t)
    (add-hook 'tuareg-mode-hook (cdr spec) t)))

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

;;; cweb https://github.com/ascherer/cweb
;; (add-to-list 'load-path (expand-file-name "site-lisp/cweb"
;;                                           user-emacs-directory))
;; (autoload 'cweb-mode "cweb" "CWEB mode." t)
;; (add-to-list 'auto-mode-alist '("\\.w\\'" . cweb-mode))
;; (add-to-list 'auto-mode-alist '("\\.ch\\'" . cweb-mode))

(provide 'init)
;;; init.el ends here
