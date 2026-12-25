(define-module (guixtras home services version-control)
  #:use-module (gnu services configuration)
  #:use-module (gnu packages guile-xyz)
  #:use-module (gnu packages version-control)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (srfi srfi-1)
  #:export (home-git-configuration
            home-git-service-type))

(define (string-or-alist? s)
  (or (string? s) (alist? s)))

(define list-of-list-of-string-or-alist? (list-of (list-of string-or-alist?)))
(define (serialize-boolean field-name value) "")
(define (serialize-string field-name value) value)

(define-configuration home-git-configuration
  (package
    (package git)
    "Package for @command{git}.")
  (path
   (string ".config/git/config")
   "Set the @var{$GIT_CONFIG_GLOBAL} environment variable.
See @command{man 1 git-config} for more information.")
  (configuration
   (list-of-list-of-string-or-alist '())
   "Git configuration written in a scheme list format.
Follows the same syntax tree as an INI file."))

(define (home-git-extensions original-config extension-configs)
  (home-git-configuration
   (inherit original-config)
   (configuration
    (append (home-git-configuration-configuration original-config)
            (append extension-configs)))))

;; See: the zsh serializer functions in (gnu home services shells)
;; @code{home-git-configuration-configuration} is the only field that
;; needs this so I can afford this bullshit, janky solution.
(define (gitconfig-file-content config)
  (let* ((raw-config (home-git-configuration-configuration config))
         (builder
          (with-extensions (list guile-ini guile-smc guile-lib)
            #~(begin
                (use-modules (ini))
                (call-with-output-file #$output
                  (lambda (port)
                    (display (scm->init '#$raw-config) port)))))))
    `((,(home-git-configuration-path config)
       ,(if (eq? raw-config '())
            (plain-file "gitconfig" "")
            (computed-file "gitconfig" builder))))))
  ;; `((,(home-git-configuration-path config)
  ;;    ,(mixed-text-file
  ;;      "gitconfig"
  ;;      (serialize-configuration
  ;;        config
  ;;        (filter-configuration-fields
  ;;         home-git-configuration-fields '(configuration))))))


(define (gitconfig-path config)
  `(("GIT_CONFIG_GLOBAL" . ,(home-git-configuration-path config))))

(define (git-package config)
  (list (home-git-configuration-package config)))

(define home-git-service-type
  (service-type
    (name 'home-git)
    (extensions
     (list (service-extension home-files-service-type
                              gitconfig-file-content)
           (service-extension home-environment-variables-service-type
                              gitconfig-path)
           (service-extension home-profile-service-type
                              git-package)))
    (compose identity)
    (extend home-git-extensions)
    (default-value (home-git-configuration))
    (description "Guix Home service that helps to configure git.")))
