(define-module (guixtras home services version-control)
  #:use-module (gnu services configuration)
  #:use-module (gnu packages version-control)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (ini))

(define gitconfig? list?)
(define (serialize-boolean field-name value) "")
(define (serialize-list field-name value) value)
(define (serialize-gitconfig field-name value)
  (scm->ini value))

(define-configuration home-git-configuration
  (package
    (package git)
    "Package for @command{git}.")
  (xdg-flavor?
   (boolean #t)
   "Whether to use an XDG-compliant git configuration")
  (configuration
   (gitconfig '())
   "Git configuration written in a scheme list format.
Follows the same syntax tree as an INI file."))

(define (home-git-extensions original-config extension-configs)
  (inherit original-config)
  (configuration
   (append (home-git-configuration-configuration original-config)
           extension-configs)))
