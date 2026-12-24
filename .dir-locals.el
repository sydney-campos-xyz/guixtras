((nil
  . ((fill-column . 80)
     (geiser-repl-per-project-p . t)
     (geiser-insert-actual-lambda . nil)
     (geiser-guile-load-init-file . t)
     (eval . (setq-local guix-directory
                         (locate-dominating-file default-directory
                                                 ".dir-locals.el")))
     (eval . (setq-local geiser-guile-init-file
                         (expand-file-name
                          ".guile-project"
                          (locate-dominating-file default-directory
                                                  ".dir-locals.el"))))))
 (c-mode . ((c-file-style . "gnu")))
 (texinfo-mode . ((fill-column . 72)))
 (scheme-mode
  . ((mode . guix-devel)
     (eval . (setq imenu-generic-expression
                   (append
                    `(("Gexp compiler"
                       ,(rx bol (zero-or-more space)
                            "(define-gexp-compiler"
                            (one-or-more space)
                            (zero-or-one "(")
                            (group (one-or-more (or word (syntax symbol)))))
                       1)
                      ("Test"
                       ,(rx bol (zero-or-more space)
                            "(test-"
                            (or "eq" "equal" "error" "assert" "equalm" "assertm")
                            (one-or-more space)
                            ?\"
                            (group (one-or-more (not (any ?\"))))
                            ?\")
                       1))
                    imenu-generic-expression)))
     (eval . (modify-syntax-entry ?~ "'"))
     (eval . (modify-syntax-entry ?$ "'"))
     (eval . (modify-syntax-entry ?+ "'")))))
