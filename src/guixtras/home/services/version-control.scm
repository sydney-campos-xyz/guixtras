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

(define gitconfig? list?)
(define (serialize-boolean field-name value) "")
(define (serialize-list field-name value) value)
(define (serialize-string field-name value) value)
(define (serialize-gitconfig field-name value)
  (with-extensions (list guile-ini)
    #~(begin
        (use-modules (ini))
        (scm->ini value))))

(define-configuration home-git-configuration
  (package
    (package git)
    "Package for @command{git}.")
  (path
   (string ".config/git/config")
   "Set the @var{$GIT_CONFIG_GLOBAL} environment variable.
See @command{man 1 git-config} for more information.")
  (configuration
   (gitconfig '())
   "Git configuration written in a scheme list format.
Follows the same syntax tree as an INI file."))

(define (home-git-extensions original-config extension-configs)
  (home-git-configuration
   (inherit original-config)
   (configuration
    (append (home-git-configuration-configuration original-config)
            (append extension-configs)))))

(define (gitconfig-file-content config)
  `((,(home-git-configuration-path config)
     ,(mixed-text-file
       ".gitconfig"
       (home-git-configuration-configuration config)))))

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
