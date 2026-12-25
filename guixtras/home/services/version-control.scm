(define-module (guixtras home services version-control)
  #:use-module (gnu services configuration)
  #:use-module (gnu packages version-control)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (ini))

(define-maybe list)
(define gitconfig? maybe-list?)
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
   (gitconfig #f)
   "Git configuration written in a scheme list format.
Follows the same syntax tree as an INI file."))
