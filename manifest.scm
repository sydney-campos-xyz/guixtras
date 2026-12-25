;; A continuación se encuentra un manifiesto equivalente a la línea de
;; órdenes proporcionada. Se puede almacenar dentro de un archivo para
;; proporcionar a cualquier orden 'guix' que acepte una opción
;; '--manifest' (o -m).

(specifications->manifest
 (list "guile-next" "just" "direnv" "guix" "emacs-no-x-toolkit" "guile-ini"))
