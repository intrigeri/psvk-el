;;; psvk.el --- SVK interface for Emacs
;;; svn co https://intrigeri.boum.org/svn/pub/psvk
;;; $Id: psvk.el 8 2006-01-06 20:20:02Z intrigeri $
;;; intrigeri@boum.org

;; Based upon psvn.el 17954 2005-12-22 23:06:36Z xsteve
;; psvn.el: Copyright (C) 2002-2004 by Stefan Reichoer <xsteve@nit.at>

;; psvn.el and psvk.el are free software; you can redistribute it
;; and/or modify it under the terms of the GNU General Public License
;; as published by the Free Software Foundation; either version 2, or
;; (at your option) any later version.

;; psvk.el and psvn.el are distributed in the hope that they will be
;; useful, but WITHOUT ANY WARRANTY; without even the implied warranty
;; of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs; see the file COPYING.  If not, write to the
;; Free Software Foundation, Inc., 59 Temple Place - Suite 330,
;; Boston, MA 02111-1307, USA.

;;; RELEASE NOTES FOR psvk.el ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 
;; I guess this should be merged back into psvn.el. I've hacked this to see how
;; possible/clever/hard it would be to do so... some day. That's why I have
;; differentiated bellow the functions that had to be modified (appart of the
;; initial s/svn/svk ;) and the ones that worked out of the box.

;; CONVERTED ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; The following functions have already been converted from svn to svk, and
;; seem to work. Others might work too, but it's not my fault.
;; Tested on:
;; * Debian GNU/Linux emacs-snapshot packages (GNU Emacs 22)
;; * SVK 1.06
;;
;; M-x svk-status: run 'svk status -v'
;; and show the result in the *svk-status* buffer.  This buffer uses
;; svk-status mode in which the following keys are defined:
;;
;; g     - svk-status-update                         run 'svk status -v'
;; M-s   - svk-status-update                         run 'svk status -v'
;; =     - svk-status-show-svk-diff                  run 'svk diff'
;; * u   - svk-status-show-svk-diff-for-marked-files run 'svk diff' on marked files
;; l     - svk-status-show-svk-log                   run 'svk log'
;; i     - svk-status-info                           run 'svk info'
;; r     - svk-status-revert                         run 'svk revert'
;; c     - svk-status-commit                         run 'svk commit'
;; a     - svk-status-add-file                       run 'svk add --non-recursive'
;; A     - svk-status-add-file-recursively           run 'svk add'
;; S-d   - svk-status-rm                             run 'svk rm'
;; I     - svk-status-parse-info
;;
;; Low-level functions:
;; * svk-log-edit-done (--targets)
;; * svk-status-base-dir (no .svn dir)
;; * svk-prop-edit-do-it: no --targets in SVK, and -F used for something else.

;; UNMODIFIED BUT WORKING ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; U     - svk-status-update-cmd                     run 'svk update'
;; M-u   - svk-status-update-cmd                     run 'svk update'
;; b     - svk-status-blame                 run 'svk blame'
;; +     - svk-status-make-directory                 run 'svk mkdir'
;; s     - svk-status-show-process-buffer
;; m     - svk-status-set-user-mark
;; u     - svk-status-unset-user-mark
;; ?     - svk-status-toggle-hide-unknown
;; _     - svk-status-toggle-hide-unmodified
;; ^     - svk-status-examine-parent
;; DEL   - svk-status-unset-user-mark-backwards
;; * ?   - svk-status-mark-unknown
;; * A   - svk-status-mark-added
;; * !   - svk-status-unset-all-usermarks
;; * M   - svk-status-mark-modified
;; * D   - svk-status-mark-deleted
;; * *   - svk-status-mark-changed
;; e     - svk-status-toggle-edit-cmd-flag
;; f     - svk-status-find-file
;; .     - svk-status-goto-root-or-return
;; o     - svk-status-find-file-other-window
;; v     - svk-status-view-file-other-window
;; h     - svk-status-use-history
;; q     - svk-status-bury-buffer
;; P l   - svk-status-property-list
;; P d   - svk-status-property-delete
;; P y   - svk-status-property-set-eol-style
;; P e   - svk-status-property-edit-one-entry
;; P x   - svk-status-property-set-executable
;; RET   - svk-status-find-file-or-examine-directory
;; w     - svk-status-copy-filename-as-kill
;; M-c   - svk-status-cleanup               run 'svk cleanup'
;; $     - svk-status-toggle-elide
;; ~     - svk-status-get-specific-revision

;; UNTESTED ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; X v   - svk-status-resolved              run 'svk resolved'
;; R     - svk-status-mv                    run 'svk mv'
;; X X   - svk-status-resolve-conflicts
;; P s   - svk-status-property-set
;; P i   - svk-status-property-ignore-file
;; P I   - svk-status-property-ignore-file-extension
;; P C-i - svk-status-property-edit-svn-ignore

;; NOT WORKING (YET) ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; E     - svk-status-ediff-with-revision

;; REMOVED ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; * svk-status-parse-commit-output: since SVK does not output the names of the
;;   committed files, the status can not be updated by
;;   svk-status-update-with-command-list; instead, svk-status-update is run
;; * C-u g - svn-status-update: run 'svn status -vu', since svk status -u does
;;   not exist
;; * V - svk-status-svkversion: AFAIK, no SVK equivalent command exist
;; * X e - svk-status-export (run 'svk export'): no need for this since a SVK
;;   working copy does not contain any metadata; cp will do the job :)
;; * rm --force does not exist in SVK

;; TODO ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; * quote some arguments for shell (filenames as args, filenames as svn:ignore,
;;   etc.)
;; * args list flattening is done by svk-status-flatten-list, no need to do it
;;   manually
;; * the functions using svk-status-get-specific-revision-internal can not work,
;;   since it needs svn-wc-adm-dir-name (.svn) that was obviously removed:
;;     - svk-status-get-specific-revision
;;     - svk-status-ediff-with-revision
;; * some functions can not work since they use --targets, which does not
;;   exist in SVK 1.06; quite easy to fix, though
;; * svk-status-base-dir: find the base checkout dir
;; * add "--" to every command line between switches and filenames list, to
;;   prevent the filenames such as '++psvk.state' to be misinterpreted as
;;   options by SVK; propose this as a patch for psvn.el, too.
;; * add SVK functions that SVN does not support
;; * use this work to add SVK support to psvn.el

;; BUGS FOUND IN psvn.el ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; * after setting/unsetting a user mark, the mark count is not updated; fixed
;;   by uncommenting the (svk-status-update-buffer) line in
;;   svk-status-apply-usermark
;; * svn-status-property-set-property: does not use file-info-list arg to feed
;;   svn-status-propedit-file-list

;; psvn.el commentary ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; psvn.el is tested with GNU Emacs 21.3 on windows, debian linux,
;; freebsd5, red hat el3 with svn 1.1.1

;; psvn.el is an interface for the revision control tool subversion
;; (see http://subversion.tigris.org)
;; psvn.el provides a similar interface for subversion as pcl-cvs for cvs.
;; At the moment the following commands are implemented:
;; M-x svn-status: run 'svn -status -v'
;; and show the result in the svn-status-buffer-name buffer (normally: *svn-status*).
;; If svn-status-verbose is set to nil, only "svn status" without "-v"
;; is run. Currently you have to toggle this variable manually.
;; This buffer uses svn-status mode in which the following keys are defined:
;; g     - svn-status-update:               run 'svn status -v'
;; M-s   - svn-status-update:               run 'svn status -v'
;; C-u g - svn-status-update:               run 'svn status -vu'
;; =     - svn-status-show-svn-diff         run 'svn diff'
;; l     - svn-status-show-svn-log          run 'svn log'
;; i     - svn-status-info                  run 'svn info'
;; r     - svn-status-revert                run 'svn revert'
;; X v   - svn-status-resolved              run 'svn resolved'
;; U     - svn-status-update-cmd            run 'svn update'
;; M-u   - svn-status-update-cmd            run 'svn update'
;; c     - svn-status-commit                run 'svn commit'
;; a     - svn-status-add-file              run 'svn add --non-recursive'
;; A     - svn-status-add-file-recursively  run 'svn add'
;; +     - svn-status-make-directory        run 'svn mkdir'
;; R     - svn-status-mv                    run 'svn mv'
;; D     - svn-status-rm                    run 'svn rm'
;; M-c   - svn-status-cleanup               run 'svn cleanup'
;; b     - svn-status-blame                 run 'svn blame'
;; X e   - svn-status-export                run 'svn export'
;; RET   - svn-status-find-file-or-examine-directory
;; ^     - svn-status-examine-parent
;; ~     - svn-status-get-specific-revision
;; E     - svn-status-ediff-with-revision
;; X X   - svn-status-resolve-conflicts
;; s     - svn-status-show-process-buffer
;; e     - svn-status-toggle-edit-cmd-flag
;; ?     - svn-status-toggle-hide-unknown
;; _     - svn-status-toggle-hide-unmodified
;; m     - svn-status-set-user-mark
;; u     - svn-status-unset-user-mark
;; $     - svn-status-toggle-elide
;; w     - svn-status-copy-filename-as-kill
;; DEL   - svn-status-unset-user-mark-backwards
;; * !   - svn-status-unset-all-usermarks
;; * ?   - svn-status-mark-unknown
;; * A   - svn-status-mark-added
;; * M   - svn-status-mark-modified
;; * D   - svn-status-mark-deleted
;; * *   - svn-status-mark-changed
;; .     - svn-status-goto-root-or-return
;; f     - svn-status-find-file
;; o     - svn-status-find-file-other-window
;; v     - svn-status-view-file-other-window
;; I     - svn-status-parse-info
;; V     - svn-status-svnversion
;; P l   - svn-status-property-list
;; P s   - svn-status-property-set
;; P d   - svn-status-property-delete
;; P e   - svn-status-property-edit-one-entry
;; P i   - svn-status-property-ignore-file
;; P I   - svn-status-property-ignore-file-extension
;; P C-i - svn-status-property-edit-svn-ignore
;; P k   - svn-status-property-set-keyword-list
;; P y   - svn-status-property-set-eol-style
;; P x   - svn-status-property-set-executable
;; h     - svn-status-use-history
;; q     - svn-status-bury-buffer

;; C-x C-j - svn-status-dired-jump

;; The output in the buffer contains this header to ease reading
;; of svn output:
;;   FPH BASE CMTD Author   em File
;; F = Filemark
;; P = Property mark
;; H = History mark
;; BASE = local base revision
;; CMTD = last committed revision
;; Author = author of change
;; em = "**" or "(Update Available)" [see `svn-status-short-mod-flag-p']
;;      if file can be updated
;; File = path/filename
;;

;; To use psvn.el put the following line in your .emacs:
;; (require 'psvn)
;; Start the svn interface with M-x svn-status

;; The latest version of psvn.el can be found at:
;;   http://www.xsteve.at/prg/emacs/psvn.el
;; Or you can check it out from the subversion repository:
;;   svn co http://svn.collab.net/repos/svn/trunk/contrib/client-side/psvn psvn

;; TODO:
;; * shortcut for svn propset svn:keywords "Date" psvn.el
;; * docstrings for the functions
;; * perhaps shortcuts for ranges, dates
;; * when editing the command line - offer help from the svn client
;; * finish svn-status-property-set
;; * Add repository browser
;; * Improve support for svn blame
;; * Get rid of all byte-compiler warnings
;; * SVK working copy support
;; * multiple independent buffers in svn-status-mode
;; There are "TODO" comments in other parts of this file as well.

;; Overview over the implemented/not (yet) implemented svn sub-commands:
;; * add                       implemented
;; * blame                     implemented
;; * cat                       implemented
;; * checkout (co)
;; * cleanup                   implemented
;; * commit (ci)               implemented
;; * copy (cp)
;; * delete (del, remove, rm)  implemented
;; * diff (di)                 implemented
;; * export                    implemented
;; * help (?, h)
;; * import
;; * info                      implemented
;; * list (ls)
;; * log                       implemented
;; * merge
;; * mkdir                     implemented
;; * move (mv, rename, ren)    implemented
;; * propdel (pdel)            implemented
;; * propedit (pedit, pe)      not needed
;; * propget (pget, pg)        used
;; * proplist (plist, pl)      implemented
;; * propset (pset, ps)        used
;; * resolved                  implemented
;; * revert                    implemented
;; * status (stat, st)         implemented
;; * switch (sw)
;; * update (up)               implemented

;; For the not yet implemented commands you should use the command line
;; svn client. If there are user requests for any missing commands I will
;; probably implement them.

;; Comments / suggestions and bug reports are welcome!

;; Development notes
;; -----------------

;; "svn-" is the package prefix used in psvn.el.  There are also longer
;; prefixes which clarify the code and help symbol completion, but they
;; are not intended to prevent name clashes with other packages.  All
;; interactive commands meant to be used only in a specific mode should
;; have names beginning with the name of that mode: for example,
;; "svn-status-add-file" in "svn-status-mode".  "psvn" should be used
;; only in names of files, customization groups, and features.  If SVK
;; support is ever added, it should use "svn-svk-" when no existing
;; prefix is applicable.

;; Many of the variables marked as `risky-local-variable' are probably
;; impossible to abuse, as the commands that read them are used only in
;; buffers that are not visiting any files.  Better safe than sorry.

;;; End of original psvn.el commentary ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Code:

(require 'easymenu)
(require 'diff-mode nil t)

;;; user setable variables
(defcustom svk-status-verbose t
  "*Add '-v' to svk status call."
  :type 'boolean
  :group 'psvk)
(defcustom svk-log-edit-file-name "++svk-log++"
  "*Name of a saved log file.
This can be either absolute, or relative to the default directory
of the *svk-log-edit* buffer."
  :type 'file
  :group 'psvk)
(put 'svk-log-edit-file-name 'risky-local-variable t)
(defcustom svk-log-edit-insert-files-to-commit t
  "*Insert the filelist to commit in the *svk-log* buffer"
  :type 'boolean
  :group 'psvk)
(defcustom svk-log-edit-use-log-edit-mode
  (and (condition-case nil (require 'log-edit) (error nil)) t)
  "*Use log-edit-mode as base for svk-log-edit-mode
This variable takes effect only when psvk.el is being loaded."
  :type 'boolean
  :group 'psvk)
(defcustom svk-status-hide-unknown nil
  "*Hide unknown files in `svk-status-buffer-name' buffer.
This can be toggled with \\[svk-status-toggle-hide-unknown]."
  :type 'boolean
  :group 'psvk)
(defcustom svk-status-hide-unmodified nil
  "*Hide unmodified files in `svk-status-buffer-name' buffer.
This can be toggled with \\[svk-status-toggle-hide-unmodified]."
  :type 'boolean
  :group 'psvk)
(defcustom svk-status-sort-status-buffer t
  "Sort the `svk-status-buffer-name' buffer.
Setting this variable to nil speeds up M-x svk-status.
However, it is possible, that the sorting is wrong in this case.
This can be toggled with \\[svk-status-toggle-sort-status-buffer]."
  :type 'boolean
  :group 'psvk)

(defcustom svk-status-unmark-files-after-list '(commit revert)
  "*List of operations after which all user marks will be removed.
Possible values are: commit, revert."
  :type '(set (const commit)
              (const revert))
  :group 'psvk)

(defcustom svk-status-preserve-window-configuration nil
  "*Try to preserve the window configuration."
  :type 'boolean
  :group 'psvk)

(defcustom svk-status-negate-meaning-of-arg-commands '()
  "*List of operations that should use a negated meaning of the prefix argument.
The supported functions are `svk-status' and `svk-status-set-user-mark'."
  :type '(set (function-item svk-status)
              (function-item svk-status-set-user-mark))
  :group 'psvk)

(defcustom svk-status-svk-executable "svk"
  "*The name of the svk executable.
This can be either absolute or looked up on `exec-path'."
  ;; Don't use (file :must-match t).  It doesn't know about `exec-path'.
  :type 'file
  :group 'psvk)
(put 'svk-status-svk-executable 'risky-local-variable t)

(defcustom svk-status-default-export-directory "~/" "*The default directory that is suggested svk export."
  :type 'file
  :group 'psvk)

(defcustom svk-status-svk-environment-var-list '()
  "*A list of environment variables that should be set for that svk process.
Each element is either a string \"VARIABLE=VALUE\" which will be added to
the environment when svk is run, or just \"VARIABLE\" which causes that
variable to be entirely removed from the environment.

You could set this for example to '(\"LANG=C\")"
  :type '(repeat string)
  :group 'psvk)
(put 'svk-status-svk-environment-var-list 'risky-local-variable t)

(defcustom svk-browse-url-function nil
  ;; If the user hasn't changed `svk-browse-url-function', then changing
  ;; `browse-url-browser-function' should affect psvk even after it has
  ;; been loaded.
  "Function to display a SVK related WWW page in a browser.
So far, this is used only for \"trac\" issue tracker integration.
By default, this is nil, which means use `browse-url-browser-function'.
Any non-nil value overrides that variable, with the same syntax."
  ;; It would be nice to show the full list of browsers supported by
  ;; browse-url, but (custom-variable-type 'browse-url-browser-function)
  ;; returns just `function' if browse-url has not yet been loaded,
  ;; and there seems to be no easy way to autoload browse-url when
  ;; the custom-type of svk-browse-url-function is actually needed.
  ;; So I'll only offer enough choices to cover all supported types.
  :type `(choice (const :tag "Specified by `browse-url-browser-function'" nil)
                 (function :value browse-url-default-browser
                           ;; In XEmacs 21.4.17, the `function' widget matches
                           ;; all objects.  Constrain it here so that alists
                           ;; fall through to the next choice.  Accept either
                           ;; a symbol (fbound or not) or a lambda expression.
                           :match ,(lambda (widget value)
                                     (or (symbolp value) (functionp value))))
                 (svk-alist :tag "Regexp/function association list"
                            :key-type regexp :value-type function
                            :value (("." . browse-url-default-browser))))
  :link '(emacs-commentary-link "browse-url")
  :group 'psvk)
;; (put 'svk-browse-url-function 'risky-local-variable t)
;; already implied by "-function" suffix

(defcustom svk-status-window-alist
  '((diff "*svk-diff*") (log "*svk-log*") (info t) (blame t) (proplist t) (update t))
  "An alist to specify which windows should be used for svk command outputs.
The following keys are supported: diff, log, info, blame, proplist, update.
The following values can be given:
nil       ... show in *svk-process* buffer
t         ... show in dedicated *svk-info* buffer
invisible ... don't show the buffer (eventually useful for update)
a string  ... show in a buffer named string"
  :type '(svk-alist
          :key-type symbol
          :value-type (group
                       (choice
                        (const :tag "Show in *svk-process* buffer" nil)
                        (const :tag "Show in dedicated *svk-info* buffer" t)
                        (const :tag "Don't show the output" invisible)
                        (string :tag "Show in a buffer named"))))
  :options '(diff log info blame proplist update)
  :group 'psvk)

(defcustom svk-status-short-mod-flag-p t
  "*Whether the mark for out of date files is short or long.

If this variable is is t, and a file is out of date (i.e., there is a newer
version in the repository than the working copy), then the file will
be marked by \"**\"

If this variable is nil, and the file is out of date then the longer phrase
\"(Update Available)\" is used.

In either case the mark gets the face
`svk-status-update-available-face', and will only be visible if
`\\[svk-status-update]' is run with a prefix argument"
  :type '(choice (const :tag "Short \"**\"" t)
                 (const :tag "Long \"(Update Available)\"" nil))
  :group 'psvk)

(defvar svk-status-debug-level 0 "The psvk.el debugging verbosity level.
The higher the number, the more debug messages are shown.

See `svk-status-message' for the meaning of values for that variable.")

(defvar svk-status-buffer-name "*svk-status*" "Name for the svk status buffer")

(defcustom svk-status-use-header-line
  (if (boundp 'header-line-format) t 'inline)
  "*Whether a header line should be used.
When t: Use the emacs header line
When 'inline: Insert the header line in the `svk-status-buffer-name' buffer
Otherwise: Don't display a header line"
  :type '(choice (const :tag "Show column titles as a header line" t)
                 (const :tag "Insert column titles as text in the buffer" inline)
                 (other :tag "No column titles" nil))
  :group 'psvk)

;;; default arguments to pass to svk commands
;; TODO: When customizing, an option menu or completion might be nice....
(defcustom svk-status-default-log-arguments '()
  "*List of arguments to pass to svk log.
\(used in `svk-status-show-svk-log'; override these by giving prefixes\)."
  :type '(repeat string)
  :group 'psvk)
(put 'svk-status-default-log-arguments 'risky-local-variable t)

(defcustom svk-status-default-commit-arguments '()
  "*List of arguments to pass to svk commit.
If you don't like recursive commits, set this value to (\"-N\")
or mark the directory before committing it.
Do not put an empty string here, except as an argument of an option:
SVK and the operating system may treat that as a file name
equivalent to \".\", so you would commit more than you intended."
  :type '(repeat string)
  :group 'psvk)
(put 'svk-status-default-commit-arguments 'risky-local-variable t)

(defcustom svk-status-default-diff-arguments '()
  "*A list of arguments that is passed to the svk diff command.
If you'd like to suppress whitespace changes use the following value:
'(\"--diff-cmd\" \"diff\" \"-x\" \"-wbBu\")"
  :type '(repeat string)
  :group 'psvk)
(put 'svk-status-default-diff-arguments 'risky-local-variable t)

(defvar svk-trac-project-root nil
  "Path for an eventual existing trac issue tracker.
This can be set with \\[svk-status-set-trac-project-root].")

(defvar svk-status-module-name nil
  "A nice short name for the actual project.
This can be set with \\[svk-status-set-module-name].")

(defvar svk-status-load-state-before-svk-status t "Load the ++psvk.state file, before running svk-status")

;;; hooks
(defvar svk-log-edit-mode-hook nil "Hook run when entering `svk-log-edit-mode'.")
(defvar svk-log-edit-done-hook nil "Hook run after commiting files via svk.")
;; (put 'svk-log-edit-mode-hook 'risky-local-variable t)
;; (put 'svk-log-edit-done-hook 'risky-local-variable t)
;; already implied by "-hook" suffix

(defvar svk-status-coding-system nil
  "A special coding system is needed for the output of svk.
svk-status-coding-system is used in svk-run-svk, if it is not nil.")

(defcustom svk-status-wash-control-M-in-process-buffers
  (eq system-type 'windows-nt)
  "*Remove any trailing ^M from the *svk-process* buffer."
  :type 'boolean
  :group 'psvk)

;;; experimental features
(defvar svk-status-track-user-input nil "Track user/password queries.
This feature is implemented via a process filter.
It is an experimental feature.")

;;; Customize group
(defgroup psvk nil
  "SVK interface for Emacs."
  :group 'tools)

(defgroup psvk-faces nil
  "psvk faces."
  :group 'psvk)


(eval-and-compile
  (require 'cl)
  (defconst svk-xemacsp (featurep 'xemacs))
  (if svk-xemacsp
      (require 'overlay)
    (require 'overlay nil t)))

(defcustom svk-status-display-full-path nil
  "Specifies how the filenames look like in the listing.
If t, their full path name will be displayed, else only the filename."
  :type 'boolean
  :group 'psvk)

(defcustom svk-status-prefix-key [(control x) (meta s)]
  "Prefix key for the psvk commands in the global keymap."
  :type '(choice (const [(control x) ?v ?S])
                 (const [(super s)])
                 (const [(hyper s)])
                 (const [(control x) ?v])
                 (const [(control x) ?V])
                 (sexp))
  :group 'psvk
  :set  (lambda (var value)
          (if (boundp var)
              (global-unset-key (symbol-value var)))
          (set var value)
          (global-set-key (symbol-value var) 'svk-global-keymap)))

;; Use the normally used mode for files ending in .~HEAD~, .~BASE~, ...
(add-to-list 'auto-mode-alist '("\\.~?\\(HEAD\\|BASE\\|PREV\\)~?\\'" ignore t))

;;; internal variables
(defvar svk-status-directory-history nil "List of visited svk working directories.")
(defvar svk-process-cmd nil)
(defvar svk-status-info nil)
(defvar svk-status-filename-to-buffer-position-cache (make-hash-table :test 'equal :weakness t))
(defvar svk-status-base-info nil)
(defvar svk-status-initial-window-configuration nil)
(defvar svk-status-default-column 23)
(defvar svk-status-default-revision-width 4)
(defvar svk-status-default-author-width 9)
(defvar svk-status-line-format " %c%c%c %4s %4s %-9s")
(defvar svk-start-of-file-list-line-number 0)
(defvar svk-status-files-to-commit nil
  "List of files to commit at `svk-log-edit-done'.
This is always set together with `svk-status-recursive-commit'.")
(defvar svk-status-recursive-commit nil
  "Non-nil if the next commit should be recursive.
This is always set together with `svk-status-files-to-commit'.")
(defvar svk-log-edit-update-log-entry nil
  "Revision number whose log entry is being edited.
This is nil if the log entry is for a new commit.")
(defvar svk-status-pre-commit-window-configuration nil)
(defvar svk-status-pre-propedit-window-configuration nil)
(defvar svk-status-head-revision nil)
(defvar svk-status-root-return-info nil)
(defvar svk-status-property-edit-must-match-flag nil)
(defvar svk-status-propedit-property-name nil)
(defvar svk-status-propedit-property-value nil)
(defvar svk-status-propedit-file-list nil)
(defvar svk-status-mode-line-process "")
(defvar svk-status-mode-line-process-status "")
(defvar svk-status-mode-line-process-edit-flag "")
(defvar svk-status-edit-svk-command nil)
(defvar svk-status-update-previous-process-output nil)
(defvar svk-status-temp-dir
  (expand-file-name
   (or
    (when (boundp 'temporary-file-directory) temporary-file-directory) ;emacs
    ;; XEmacs 21.4.17 can return "/tmp/kalle" from (temp-directory).
    ;; `file-name-as-directory' adds a slash so we can append a file name.
    (when (fboundp 'temp-directory) (file-name-as-directory (temp-directory)))
    "/tmp/")) "The directory that is used to store temporary files for psvk.")
;; Because `temporary-file-directory' is not a risky local variable in
;; GNU Emacs 22.0.51, we don't mark `svk-status-temp-dir' as such either.
(defvar svk-temp-suffix (make-temp-name "."))
(put 'svk-temp-suffix 'risky-local-variable t)
(defvar svk-status-temp-file-to-remove nil)
(put 'svk-status-temp-file-to-remove 'risky-local-variable t)
(defvar svk-status-temp-arg-file (concat svk-status-temp-dir "svk.arg" svk-temp-suffix))
(put 'svk-status-temp-arg-file 'risky-local-variable t)
(defvar svk-status-options nil)
(defvar svk-status-remote)
(defvar svk-status-commit-rev-number nil)
(defvar svk-status-operated-on-dot nil)
(defvar svk-status-elided-list nil)
(defvar svk-status-custom-hide-function nil)
;; (put 'svk-status-custom-hide-function 'risky-local-variable t)
;; already implied by "-function" suffix
(defvar svk-status-get-specific-revision-file-info)
(defvar svk-status-last-output-buffer-name)
(defvar svk-transient-buffers)
(defvar svk-ediff-windows)
(defvar svk-ediff-result)

;; Emacs 21 defines these in ediff-init.el but it seems more robust
;; to just declare the variables here than try to load that file.
;; It is Ediff's job to declare these as risky-local-variable if needed.
(defvar ediff-buffer-A)
(defvar ediff-buffer-B)
(defvar ediff-buffer-C)
(defvar ediff-quit-hook)

;; Ditto for log-edit.el.
(defvar log-edit-initial-files)
(defvar log-edit-callback)
(defvar log-edit-listfun)

;; Ediff does not use this variable in GNU Emacs 20.7, GNU Emacs 21.4,
;; nor XEmacs 21.4.17.  However, pcl-cvs (a.k.a. pcvs) does.
;; TODO: Check if this should be moved into the "svk-" namespace.
(defvar ediff-after-quit-destination-buffer)

;; That is an example for the svk-status-custom-hide-function:
;; (setq svk-status-custom-hide-function 'svk-status-hide-pyc-files)
;; (defun svk-status-hide-pyc-files (info)
;;   "Hide all pyc files in the `svk-status-buffer-name' buffer."
;;   (let* ((fname (svk-status-line-info->filename-nondirectory info))
;;          (fname-len (length fname)))
;;     (and (> fname-len 4) (string= (substring fname (- fname-len 4)) ".pyc"))))

;;; faces
(defface svk-status-marked-face
  '((((type tty) (class color)) (:foreground "green" :weight light))
    (((class color) (background light)) (:foreground "green3"))
    (((class color) (background dark)) (:foreground "palegreen2"))
    (t (:weight bold)))
  "Face to highlight the mark for user marked files in svk status buffers."
  :group 'psvk-faces)

(defface svk-status-marked-popup-face
  '((((type tty) (class color)) (:foreground "green" :weight light))
    (((class color) (background light)) (:foreground "green3"))
    (((class color) (background dark)) (:foreground "palegreen2"))
    (t (:weight bold)))
  "Face to highlight the actual file, if a popup menu is activated."
  :group 'psvk-faces)

(defface svk-status-update-available-face
  '((((type tty) (class color)) (:foreground "magenta" :weight light))
    (((class color) (background light)) (:foreground "magenta"))
    (((class color) (background dark)) (:foreground "yellow"))
    (t (:weight bold)))
  "Face used to highlight the 'out of date' mark.
\(i.e., the mark used when there is a newer version in the repository
than the working copy.\)

See also `svk-status-short-mod-flag-p'."
  :group 'psvk-faces)

;based on cvs-filename-face
(defface svk-status-directory-face
  '((((type tty) (class color)) (:foreground "lightblue" :weight light))
    (((class color) (background light)) (:foreground "blue4"))
    (((class color) (background dark)) (:foreground "lightskyblue1"))
    (t (:weight bold)))
  "Face for directories in svk status buffers.
See `svk-status--line-info->directory-p' for what counts as a directory."
  :group 'psvk-faces)

;based on font-lock-comment-face
(defface svk-status-filename-face
  '((((class color) (background light)) (:foreground "chocolate"))
    (((class color) (background dark)) (:foreground "beige")))
  "Face for non-directories in svk status buffers.
See `svk-status--line-info->directory-p' for what counts as a directory."
  :group 'psvk-faces)

;based on font-lock-warning-face
(defface svk-status-locked-face
  '((t
     (:weight bold :foreground "Red")))
  "Face for the phrase \"[ LOCKED ]\" `svk-status-buffer-name' buffers."
  :group 'psvk-faces)

;based on vhdl-font-lock-directive-face
(defface svk-status-switched-face
  '((((class color)
      (background light))
     (:foreground "CadetBlue"))
    (((class color)
      (background dark))
     (:foreground "Aquamarine"))
    (t
     (:bold t :italic t)))
  "Face for the phrase \"(switched)\" non-directories in svk status buffers."
  :group 'psvk-faces)

(defvar svk-highlight t)
;; stolen from PCL-CVS
(defun svk-add-face (str face &optional keymap)
  "Return string STR decorated with the specified FACE.
If `svk-highlight' is nil then just return STR."
  (when svk-highlight
    ;; Do not use `list*'; cl.el might not have been loaded.  We could
    ;; put (require 'cl) at the top but let's try to manage without.
    (add-text-properties 0 (length str)
                         `(face ,face
                                mouse-face highlight)
;; 18.10.2004: the keymap parameter is not used (yet) in psvk.el
;;                           ,@(when keymap
;;                               `(mouse-face highlight
;;                                 local-map ,keymap)))
                         str))
  str)

(defun svk-status-maybe-add-face (condition text face)
  "If CONDITION then add FACE to TEXT.
Else return TEXT unchanged."
  (if condition
      (svk-add-face text face)
    text))

(defun svk-status-choose-face-to-add (condition text face1 face2)
  "If CONDITION then add FACE1 to TEXT, else add FACE2 to TEXT."
  (if condition
      (svk-add-face text face1)
    (svk-add-face text face2)))

(defun svk-status-maybe-add-string (condition string face)
  "If CONDITION then return STRING decorated with FACE.
Otherwise, return \"\"."
  (if condition
      (svk-add-face string face)
    ""))

; compatibility
; emacs 20
(defalias 'svk-point-at-eol
  (if (fboundp 'point-at-eol) 'point-at-eol 'line-end-position))
(defalias 'svk-point-at-bol
  (if (fboundp 'point-at-bol) 'point-at-bol 'line-beginning-position))
(defalias 'svk-read-directory-name
  (if (fboundp 'read-directory-name) 'read-directory-name 'read-file-name))

(eval-when-compile
  (if (not (fboundp 'gethash))
      (require 'cl-macs)))
(defalias 'svk-puthash (if (fboundp 'puthash) 'puthash 'cl-puthash))

; xemacs
;; Evaluate the defsubst at compile time, so that the byte compiler
;; knows the definition and can inline calls.  It cannot detect the
;; defsubst automatically from within the if form.
(eval-and-compile
  (if (fboundp 'match-string-no-properties)
      (defalias 'svk-match-string-no-properties 'match-string-no-properties)
    (defsubst svk-match-string-no-properties (match)
      (buffer-substring-no-properties (match-beginning match) (match-end match)))))

;; XEmacs 21.4.17 does not have an `alist' widget.  Define a replacement.
;; To find out whether the `alist' widget exists, we cannot check just
;; (get 'alist 'widget-type), because GNU Emacs 21.4 defines it in
;; "wid-edit.el", which is not preloaded; it will be autoloaded when
;; `widget-create' is called.  Instead, we call `widgetp', which is
;; also autoloaded from "wid-edit.el".  XEmacs 21.4.17 does not have
;; `widgetp' either, so we check that first.
(if (and (fboundp 'widgetp) (widgetp 'alist))
    (define-widget 'svk-alist 'alist
      "An association list.
Use this instead of `alist', for XEmacs 21.4 compatibility.")
  (define-widget 'svk-alist 'list
    "An association list.
Use this instead of `alist', for XEmacs 21.4 compatibility."
    :convert-widget 'svk-alist-convert-widget
    :tag "Association List"
    :key-type 'sexp
    :value-type 'sexp)
  (defun svk-alist-convert-widget (widget)
    (let* ((value-type (widget-get widget :value-type))
           (option-widgets (loop for option in (widget-get widget :options)
                             collect `(cons :format "%v"
                                            (const :format "%t: %v\n"
                                                   :tag "Key"
                                                   ,option)
                                            ,value-type))))
      (widget-put widget :args
                  `(,@(when option-widgets
                        `((set :inline t :format "%v"
                               ,@option-widgets)))
                    (editable-list :inline t
                                   (cons :format "%v"
                                         ,(widget-get widget :key-type)
                                         ,value-type)))))
    widget))

(defvar svk-global-keymap nil "Global keymap for psvk.el.
To bind this to a different key, customize `svk-status-prefix-key'.")
(put 'svk-global-keymap 'risky-local-variable t)
(when (not svk-global-keymap)
  (setq svk-global-keymap (make-sparse-keymap))
  (define-key svk-global-keymap (kbd "s") 'svk-status-this-directory)
  (define-key svk-global-keymap (kbd "l") 'svk-status-show-svk-log)
  (define-key svk-global-keymap (kbd "u") 'svk-status-update-cmd)
  (define-key svk-global-keymap (kbd "=") 'svk-status-show-svk-diff)
  (define-key svk-global-keymap (kbd "c") 'svk-status-commit))

(defvar svk-status-diff-mode-map ()
  "Keymap used in `svk-status-diff-mode' for additional commands that are not defined in diff-mode.")
(put 'svk-status-diff-mode-map 'risky-local-variable t) ;for Emacs 20.7

(when (not svk-status-diff-mode-map)
  (setq svk-status-diff-mode-map (copy-keymap diff-mode-shared-map))
  (define-key svk-status-diff-mode-map [?w] 'svk-status-diff-save-current-defun-as-kill))

(defvar svk-global-trac-map ()
  "Subkeymap used in `svk-global-keymap' for trac issue tracker commands.")
(put 'svk-global-trac-map 'risky-local-variable t) ;for Emacs 20.7
(when (not svk-global-trac-map)
  (setq svk-global-trac-map (make-sparse-keymap))
  (define-key svk-global-trac-map (kbd "t") 'svk-trac-browse-timeline)
  (define-key svk-global-trac-map (kbd "i") 'svk-trac-browse-ticket)
  (define-key svk-global-trac-map (kbd "c") 'svk-trac-browse-changeset)
  (define-key svk-global-keymap (kbd "t") svk-global-trac-map))

;; The setter of `svk-status-prefix-key' makes a binding in the global
;; map refer to the `svk-global-keymap' symbol, rather than directly
;; to the keymap.  Emacs then implicitly uses the symbol-function.
;; This has the advantage that `describe-bindings' (C-h b) can show
;; the name of the keymap and link to its documentation.
(defalias 'svk-global-keymap svk-global-keymap)
;; `defalias' of GNU Emacs 21.4 doesn't allow a docstring argument.
(put 'svk-global-keymap 'function-documentation
     '(documentation-property 'svk-global-keymap 'variable-documentation t))

(defun svk-status-message (level &rest args)
  "If LEVEL is lower than `svk-status-debug-level' print ARGS using `message'.

Guideline for numbers:
1 - error messages, 3 - non-serious error messages, 5 - messages for things
that take a long time, 7 - not very important messages on stuff, 9 - messages
inside loops."
  (if (<= level svk-status-debug-level)
      (apply 'message args)))

(defun svk-status-flatten-list (list)
  "Flatten any lists within ARGS, so that there are no sublists."
  (loop for item in list
        if (listp item) nconc (svk-status-flatten-list item)
        else collect item))

(defvar svk-status-display-new-status-buffer nil)
;;;###autoload
(defun svk-status (dir &optional arg)
  "Examine the status of SVK working copy in directory DIR."
  (interactive (list (svk-read-directory-name "SVK status directory: "
                                        nil default-directory nil)
                     current-prefix-arg))
  (setq arg (svk-status-possibly-negate-meaning-of-arg arg 'svk-status))
  (unless (file-directory-p dir)
    (error "%s is not a directory" dir))
  (if (not
       (string-match
	"^Checkout Path:"
	(shell-command-to-string (concat "svk info " (expand-file-name dir)))))
      (when (y-or-n-p
             (concat dir " does not seem to be a SVK working copy. "
                     "Run dired instead? "))
        (dired dir))
    (setq dir (file-name-as-directory dir))
    (when svk-status-load-state-before-svk-status
      (unless (string= dir (car svk-status-directory-history))
        (svk-status-load-state t)))
    (setq svk-status-directory-history (delete dir svk-status-directory-history))
    (add-to-list 'svk-status-directory-history dir)
    (if (string= (buffer-name) svk-status-buffer-name)
        (setq svk-status-display-new-status-buffer nil)
      (setq svk-status-display-new-status-buffer t)
      ;;(message "psvk: Saving initial window configuration")
      (setq svk-status-initial-window-configuration (current-window-configuration)))
    (let* ((status-buf (get-buffer-create svk-status-buffer-name))
           (proc-buf (get-buffer-create "*svk-process*"))
           (status-option (if svk-status-verbose "-v" "")))
      (save-excursion
        (set-buffer status-buf)
        (setq default-directory dir)
        (set-buffer proc-buf)
        (setq default-directory dir
              svk-status-remote (when arg t))
        (svk-run-svk t t 'status "status" status-option)))))

(defun svk-status-this-directory (arg)
  "Run `svk-status' for the `default-directory'"
  (interactive "P")
  (svk-status default-directory arg))

(defun svk-status-use-history ()
  (interactive)
  (let* ((hist svk-status-directory-history)
         (dir (read-from-minibuffer "svk-status on directory: "
                              (cadr svk-status-directory-history)
                              nil nil 'hist)))
    (if (file-directory-p dir)
        (svk-status dir)
      (error "%s is not a directory" dir))))

(defun svk-process-environment ()
  "Construct the environment for the svk process.
It is a combination of `svk-status-svk-environment-var-list' and
the usual `process-environment'."
  ;; If there are duplicate elements in `process-environment', then GNU
  ;; Emacs 21.4 guarantees that the first one wins; but GNU Emacs 20.7
  ;; and XEmacs 21.4.17 don't document what happens.  We'll just remove
  ;; any duplicates ourselves, then.  This also gives us an opportunity
  ;; to handle the "VARIABLE" syntax that none of them supports.
  (loop with found = '()
        for elt in (append svk-status-svk-environment-var-list
                           process-environment)
        for has-value = (string-match "=" elt)
        for name = (substring elt 0 has-value)
        unless (member name found)
          do (push name found)
          and when has-value
            collect elt))

(defun svk-run-svk (run-asynchron clear-process-buffer cmdtype &rest arglist)
  "Run svk with arguments ARGLIST.

If RUN-ASYNCHRON is t then run svk asynchronously.

If CLEAR-PROCESS-BUFFER is t then erase the contents of the
*svk-process* buffer before commencing.

CMDTYPE is a symbol such as 'mv, 'revert, or 'add, representing the
command to run.

ARGLIST is a list of arguments \(which must include the command name,
for example: '(\"revert\" \"file1\"\)
ARGLIST is flattened and any every nil value is discarded.

If the variable `svk-status-edit-svk-command' is non-nil then the user
is prompted for give extra arguments, which are appended to ARGLIST."
  (setq arglist (svk-status-flatten-list arglist))
  (if (eq (process-status "svk") nil)
      (progn
        (when svk-status-edit-svk-command
          (setq arglist (append arglist
                                (split-string
                                 (read-from-minibuffer
                                  (format "Run `svk %s' with extra arguments: "
                                          (mapconcat 'identity arglist " "))))))
          (when (eq svk-status-edit-svk-command t)
            (svk-status-toggle-edit-cmd-flag t))
          (message "svk-run-svk %s: %S" cmdtype arglist))
        (let* ((proc-buf (get-buffer-create "*svk-process*"))
               (svk-exe svk-status-svk-executable)
               (svk-proc))
          (when (listp (car arglist))
            (setq arglist (car arglist)))
          (save-excursion
            (set-buffer proc-buf)
            (when svk-status-coding-system
              (setq buffer-file-coding-system svk-status-coding-system))
            (setq buffer-read-only nil)
            (fundamental-mode)
            (if clear-process-buffer
                (delete-region (point-min) (point-max))
              (goto-char (point-max)))
            (setq svk-process-cmd cmdtype)
            (setq svk-status-mode-line-process-status (format " running %s" cmdtype))
            (svk-status-update-mode-line)
            (sit-for 0.1)
            (if run-asynchron
                (progn
                  (message "running asynchron: %s %S" svk-exe arglist)
                  (sit-for 7)
                  (let ((process-environment (svk-process-environment))
                        (process-connection-type nil))
                    ;; Communicate with the subprocess via pipes rather
                    ;; than via a pseudoterminal, so that if the svk+ssh
                    ;; scheme is being used, SSH will not ask for a
                    ;; passphrase via stdio; psvk.el is currently unable
                    ;; to answer such prompts.  Instead, SSH will run
                    ;; x11-ssh-askpass if possible.  If Emacs is being
                    ;; run on a TTY without $DISPLAY, this will fail; in
                    ;; such cases, the user should start ssh-agent and
                    ;; then run ssh-add explicitly.
                    (setq svk-proc (apply 'start-process "svk" proc-buf svk-exe arglist)))
                  (set-process-sentinel svk-proc 'svk-process-sentinel)
                  (when svk-status-track-user-input
                    (set-process-filter svk-proc 'svk-process-filter)))
              (message "running synchron: %s %S" svk-exe arglist)
              (let ((process-environment (svk-process-environment)))
                ;; `call-process' ignores `process-connection-type' and
                ;; never opens a pseudoterminal.
                (apply 'call-process svk-exe nil proc-buf nil arglist))
              (setq svk-status-mode-line-process-status "")
              (svk-status-update-mode-line)))))
    (error "You can only run one svk process at once!")))

(defun svk-process-sentinel-fixup-path-seperators()
  (when (eq system-type 'windows-nt)
      ;; convert path separator to UNIX style
      (save-excursion
        (goto-char (point-min))
        (while (search-forward "\\" nil t)
          (replace-match "/")))))

(defun svk-process-sentinel (process event)
  ;;(princ (format "Process: %s had the event `%s'" process event)))
  ;;(save-excursion
  (let ((act-buf (current-buffer)))
    (set-buffer (process-buffer process))
    (setq svk-status-mode-line-process-status "")
    (svk-status-update-mode-line)
    (cond ((string= event "finished\n")
           (cond ((eq svk-process-cmd 'status)
                  ;;(message "svk status finished")
                  (svk-process-sentinel-fixup-path-seperators)
                  (svk-parse-status-result)
                  (set-buffer act-buf)
                  (svk-status-update-buffer)
                  (when svk-status-update-previous-process-output
                    (set-buffer (process-buffer process))
                    (delete-region (point-min) (point-max))
                    (insert "Output from svk command:\n")
                    (insert svk-status-update-previous-process-output)
                    (goto-char (point-min))
                    (setq svk-status-update-previous-process-output nil))
                  (when svk-status-display-new-status-buffer
                    (set-window-configuration svk-status-initial-window-configuration)
                    (switch-to-buffer svk-status-buffer-name)))
                 ((eq svk-process-cmd 'log)
                  (svk-status-show-process-output 'log t)
                  (pop-to-buffer svk-status-last-output-buffer-name)
                  (svk-log-view-mode)
                  (forward-line 3)
                  (font-lock-fontify-buffer)
                  (message "svk log finished"))
                 ((eq svk-process-cmd 'info)
                  (svk-status-show-process-output 'info t)
                  (message "svk info finished"))
                 ((eq svk-process-cmd 'parse-info)
                  (svk-status-parse-info-result))
                 ((eq svk-process-cmd 'blame)
                  (svk-status-show-process-output 'blame t)
                  (message "svk blame finished"))
                 ((eq svk-process-cmd 'commit)
                  (svk-process-sentinel-fixup-path-seperators)
                  (svk-status-remove-temp-file-maybe)
                  (when (member 'commit svk-status-unmark-files-after-list)
                    (svk-status-unset-all-usermarks))
                  (svk-status-update)
                  (run-hooks 'svk-log-edit-done-hook)
                  (setq svk-status-files-to-commit nil
                        svk-status-recursive-commit nil)
                  (svk-log-edit-erase-edit-buffer)
                  (message "svk commit finished"))
                 ((eq svk-process-cmd 'update)
                  (svk-status-show-process-output 'update t)
                  (svk-status-update)
                   (message "svk update finished"))
                 ((eq svk-process-cmd 'add)
                  (svk-status-update-with-command-list (svk-status-parse-ar-output))
                  (message "svk add finished"))
                 ((eq svk-process-cmd 'mkdir)
                  (svk-status-update)
                  (message "svk mkdir finished"))
                 ((eq svk-process-cmd 'revert)
                  (when (member 'revert svk-status-unmark-files-after-list)
                    (svk-status-unset-all-usermarks))
                  (svk-status-update)
                  (message "svk revert finished"))
                 ((eq svk-process-cmd 'resolved)
                  (svk-status-update)
                  (message "svk resolved finished"))
                 ((eq svk-process-cmd 'mv)
                  (svk-status-update)
                  (message "svk mv finished"))
                 ((eq svk-process-cmd 'rm)
                  (svk-status-update-with-command-list (svk-status-parse-ar-output))
                  (message "svk rm finished"))
                 ((eq svk-process-cmd 'cleanup)
                  (message "svk cleanup finished"))
                 ((eq svk-process-cmd 'proplist)
                  (svk-status-show-process-output 'proplist t)
                  (message "svk proplist finished"))
                 ((eq svk-process-cmd 'proplist-parse)
                  (svk-status-property-parse-property-names))
                 ((eq svk-process-cmd 'propset)
                  (svk-status-remove-temp-file-maybe)
                  (svk-status-update))
                 ((eq svk-process-cmd 'propdel)
                  (svk-status-update))))
          ((string= event "killed\n")
           (message "svk process killed"))
          ((string-match "exited abnormally" event)
           (while (accept-process-output process 0 100))
           ;; find last error message and show it.
           (goto-char (point-max))
           (message "svk failed: %s"
                    (if (re-search-backward "^svk: \\(.*\\)" nil t)
                        (match-string 1)
                      event)))
          (t
           (message "svk process had unknown event: %s" event))
          (svk-status-show-process-output nil t))))

(defun svk-process-filter (process str)
  (save-window-excursion
    (set-buffer "*svk-process*")
    ;;(message "svk-process-filter: %s" str)
    (goto-char (point-max))
    (insert str)
    (save-excursion
      (goto-char (line-beginning-position))
      (when (looking-at "Password for '\\(.+\\)': ")
        ;(svk-status-show-process-buffer)
        (let ((passwd (read-passwd
                       (format "Enter svk password for %s: " (match-string 1)))))
          (svk-process-send-string (concat passwd "\n") t)))
      (when (looking-at "Username: ")
        (let ((user-name (read-string "Username for svk operation: ")))
          (svk-process-send-string (concat user-name "\n")))))))

(defun svk-parse-rev-num (str)
  (if (and str (stringp str)
           (save-match-data (string-match "^[0-9]+" str)))
      (string-to-number str)
    -1))

(defsubst svk-status-make-ui-status ()
  "Make a ui-status structure for a file in a svk working copy.
The initial values in the structure returned by this function
are good for a file or directory that the user hasn't seen before.

The ui-status structure keeps track of how the file or directory
should be displayed in svk-status mode.  Updating the svk-status
buffer from the working copy preserves the ui-status if possible.
User commands modify this structure; each file or directory must
thus have its own copy.

Currently, the ui-status is a list (USER-MARK USER-ELIDE).
USER-MARK is non-nil iff the user has marked the file or directory,
  typically with `svk-status-set-user-mark'.  To read USER-MARK,
  call `svk-status-line-info->has-usermark'.
USER-ELIDE is non-nil iff the user has elided the file or directory
  from the svk-status buffer, typically with `svk-status-toggle-elide'.
  To read USER-ELIDE, call `svk-status-line-info->user-elide'.

Call `svk-status-line-info->ui-status' to access the whole ui-status
structure."
  (list nil nil))

(defun svk-status-make-dummy-dirs (dir-list old-ui-information)
  (append (mapcar (lambda (dir)
                    (list (or (gethash dir old-ui-information)
                              (svk-status-make-ui-status))
                          32 nil dir -1 -1 "?" nil nil nil nil))
                  dir-list)
          svk-status-info))


(defun svk-parse-status-result ()
  "Parse the *svk-process* buffer.
The results are used to build the `svk-status-info' variable."
  (setq svk-status-head-revision nil)
  (save-excursion
    (let ((old-ui-information (svk-status-ui-information-hash-table))
          (svk-marks)
          (svk-file-mark)
          (svk-property-mark)
          (svk-locked-mark)
          (svk-with-history-mark)
          (svk-switched-mark)
          (svk-update-mark)
          (local-rev)
          (last-change-rev)
          (author)
          (path)
          (dir)
          (revision-width svk-status-default-revision-width)
          (author-width svk-status-default-author-width)
          (svk-marks-length (if (and svk-status-verbose svk-status-remote)
                                8 5))
          (dir-set '(".")))
      (set-buffer "*svk-process*")
      (setq svk-status-info nil)
      (goto-char (point-min))
      (while (< (point) (point-max))
        (cond
         ((= (svk-point-at-eol) (svk-point-at-bol)) ;skip blank lines
          nil)
         ((looking-at "Status against revision:[ ]+\\([0-9]+\\)")
          ;; the above message appears for the main listing plus once for each svn:externals entry
          (unless svk-status-head-revision
            (setq svk-status-head-revision (match-string 1))))
         ((looking-at "Performing status on external item at '\\(.*\\)'")
          ;; The *next* line has info about the directory named in svn:externals
          ;; [ie the directory in (match-string 1)]
          ;; we should parse it, and merge the info with what we have already know
          ;; but for now just ignore the line completely
          (forward-line)
          )
         (t
          (setq svk-marks (buffer-substring (point) (+ (point) svk-marks-length))
                svk-file-mark (elt svk-marks 0)         ; 1st column - M,A,C,D,G,? etc
                svk-property-mark (elt svk-marks 1)     ; 2nd column - M,C (properties)
                svk-locked-mark (elt svk-marks 2)       ; 3rd column - L or blank
                svk-with-history-mark (elt svk-marks 3) ; 4th column - + or blank
                svk-switched-mark (elt svk-marks 4))     ; 5th column - S or blank
          (if (and svk-status-verbose svk-status-remote)
              (setq svk-update-mark (elt svk-marks 7))) ; 8th column - * or blank
          (when (eq svk-property-mark ?\ )     (setq svk-property-mark nil))
          (when (eq svk-locked-mark ?\ )       (setq svk-locked-mark nil))
          (when (eq svk-with-history-mark ?\ ) (setq svk-with-history-mark nil))
          (when (eq svk-switched-mark ?\ )     (setq svk-switched-mark nil))
          (when (eq svk-update-mark ?\ )       (setq svk-update-mark nil))
          (forward-char svk-marks-length)
          (skip-chars-forward " ")
          (cond
           ((looking-at "\\([-?]\\|[0-9]+\\) +\\([-?]\\|[0-9]+\\) +\\([^ ]+\\) *\\(.+\\)$")
            (setq local-rev (svk-parse-rev-num (match-string 1))
                  last-change-rev (svk-parse-rev-num (match-string 2))
                  author (match-string 3)
                  path (match-string 4)))
           ((looking-at "\\([-?]\\|[0-9]+\\) +\\([^ ]+\\)$")
            (setq local-rev (svk-parse-rev-num (match-string 1))
                  last-change-rev -1
                  author "?"
                  path (match-string 2)))
           ((looking-at "\\(.*\\)")
            (setq path (match-string 1)
                  local-rev -1
                  last-change-rev -1
                  author (if (eq svk-file-mark 88) "" "?"))) ;clear author of svn:externals dirs
           (t
            (error "Unknown status line format")))
          (unless path (setq path "."))
          (setq dir (file-name-directory path))
          (if (and (not svk-status-verbose) dir)
              (let ((dirname (directory-file-name dir)))
                (if (not (member dirname dir-set))
                    (setq dir-set (cons dirname dir-set)))))
          (setq svk-status-info (cons (list (or (gethash path old-ui-information)
                                                (svk-status-make-ui-status))
                                            svk-file-mark
                                            svk-property-mark
                                            path
                                            local-rev
                                            last-change-rev
                                            author
                                            svk-update-mark
                                            svk-locked-mark
                                            svk-with-history-mark
                                            svk-switched-mark)
                                      svk-status-info))
          (setq revision-width (max revision-width
                                    (length (number-to-string local-rev))
                                    (length (number-to-string last-change-rev))))
          (setq author-width (max author-width (length author)))))
        (forward-line 1))
      (unless svk-status-verbose
        (setq svk-status-info (svk-status-make-dummy-dirs dir-set
                                                          old-ui-information)))
      (setq svk-status-default-column
            (+ 6 revision-width revision-width author-width
               (if svk-status-short-mod-flag-p 3 0)))
      (setq svk-status-line-format (format " %%c%%c%%c %%%ds %%%ds %%-%ds"
                                           revision-width
                                           revision-width
                                           author-width))
      (setq svk-status-info (nreverse svk-status-info))
      (when svk-status-sort-status-buffer
        (setq svk-status-info (sort svk-status-info 'svk-status-sort-predicate))))))

;;(string-lessp "." "%") => nil
;(svk-status-sort-predicate '(t t t ".") '(t t t "%")) => t
(defun svk-status-sort-predicate (a b)
  "Return t if A should appear before B in the `svk-status-buffer-name' buffer.
A and B must be line-info's."
  (string-lessp (concat (svk-status-line-info->full-path a) "/")
                (concat (svk-status-line-info->full-path b) "/")))

(defun svk-status-remove-temp-file-maybe ()
  "Remove any (no longer required) temporary files created by psvk.el."
  (when svk-status-temp-file-to-remove
    (when (file-exists-p svk-status-temp-file-to-remove)
      (delete-file svk-status-temp-file-to-remove))
    (when (file-exists-p svk-status-temp-arg-file)
      (delete-file svk-status-temp-arg-file))
    (setq svk-status-temp-file-to-remove nil)))

(defun svk-status-remove-control-M ()
  "Remove ^M at end of line in the whole buffer."
  (interactive)
  (let ((buffer-read-only nil))
    (save-match-data
      (save-excursion
        (goto-char (point-min))
        (while (re-search-forward "\r$" (point-max) t)
          (replace-match "" nil nil))))))

(condition-case nil
    ;;(easy-menu-add-item nil '("tools") ["SVK Status" svk-status t] "PCL-CVS")
    (easy-menu-add-item nil '("tools") ["SVK Status" svk-status t])
  (error (message "psvk: could not install menu")))

(defvar svk-status-mode-map () "Keymap used in `svk-status-mode' buffers.")
(put 'svk-status-mode-map 'risky-local-variable t) ;for Emacs 20.7
(defvar svk-status-mode-mark-map ()
  "Subkeymap used in `svk-status-mode' for mark commands.")
(put 'svk-status-mode-mark-map      'risky-local-variable t) ;for Emacs 20.7
(defvar svk-status-mode-property-map ()
  "Subkeymap used in `svk-status-mode' for property commands.")
(put 'svk-status-mode-property-map  'risky-local-variable t) ;for Emacs 20.7
(defvar svk-status-mode-options-map ()
  "Subkeymap used in `svk-status-mode' for option commands.")
(put 'svk-status-mode-options-map   'risky-local-variable t) ;for Emacs 20.7
(defvar svk-status-mode-trac-map ()
  "Subkeymap used in `svk-status-mode' for trac issue tracker commands.")
(put 'svk-status-mode-trac-map      'risky-local-variable t) ;for Emacs 20.7
(defvar svk-status-mode-extension-map ()
  "Subkeymap used in `svk-status-mode' for some seldom used commands.")
(put 'svk-status-mode-extension-map 'risky-local-variable t) ;for Emacs 20.7

(when (not svk-status-mode-map)
  (setq svk-status-mode-map (make-sparse-keymap))
  (suppress-keymap svk-status-mode-map)
  ;; Don't use (kbd "<return>"); it's unreachable with GNU Emacs 21.3 on a TTY.
  (define-key svk-status-mode-map (kbd "RET") 'svk-status-find-file-or-examine-directory)
  (define-key svk-status-mode-map (kbd "<mouse-2>") 'svk-status-mouse-find-file-or-examine-directory)
  (define-key svk-status-mode-map (kbd "^") 'svk-status-examine-parent)
  (define-key svk-status-mode-map (kbd "s") 'svk-status-show-process-buffer)
  (define-key svk-status-mode-map (kbd "f") 'svk-status-find-files)
  (define-key svk-status-mode-map (kbd "o") 'svk-status-find-file-other-window)
  (define-key svk-status-mode-map (kbd "v") 'svk-status-view-file-other-window)
  (define-key svk-status-mode-map (kbd "e") 'svk-status-toggle-edit-cmd-flag)
  (define-key svk-status-mode-map (kbd "g") 'svk-status-update)
  (define-key svk-status-mode-map (kbd "M-s") 'svk-status-update) ;; PCL-CVS compatibility
  (define-key svk-status-mode-map (kbd "q") 'svk-status-bury-buffer)
  (define-key svk-status-mode-map (kbd "h") 'svk-status-use-history)
  (define-key svk-status-mode-map (kbd "m") 'svk-status-set-user-mark)
  (define-key svk-status-mode-map (kbd "u") 'svk-status-unset-user-mark)
  ;; This matches a binding of `dired-unmark-all-files' in `dired-mode-map'
  ;; of both GNU Emacs and XEmacs.  It seems unreachable with XEmacs on
  ;; TTY, but if that's a problem then its Dired needs fixing too.
  ;; Or you could just use "*!".
  (define-key svk-status-mode-map "\M-\C-?" 'svk-status-unset-all-usermarks)
  ;; The key that normally deletes characters backwards should here
  ;; instead unmark files backwards.  In GNU Emacs, that would be (kbd
  ;; "DEL") aka [?\177], but XEmacs treats those as [(delete)] and
  ;; would bind a key that normally deletes forwards.  [(backspace)]
  ;; is unreachable with GNU Emacs on a tty.  Try to recognize the
  ;; dialect and act accordingly.
  ;;
  ;; XEmacs has a `delete-forward-p' function that checks the
  ;; `delete-key-deletes-forward' option.  We don't use those, for two
  ;; reasons: psvk.el may be loaded before user customizations, and
  ;; XEmacs allows simultaneous connections to multiple devices with
  ;; different keyboards.
  (define-key svk-status-mode-map
              (if (member (kbd "DEL") '([(delete)] [delete]))
                  [(backspace)]         ; XEmacs
                (kbd "DEL"))            ; GNU Emacs
              'svk-status-unset-user-mark-backwards)
  (define-key svk-status-mode-map (kbd "$") 'svk-status-toggle-elide)
  (define-key svk-status-mode-map (kbd "w") 'svk-status-copy-filename-as-kill)
  (define-key svk-status-mode-map (kbd ".") 'svk-status-goto-root-or-return)
  (define-key svk-status-mode-map (kbd "I") 'svk-status-parse-info)
  (define-key svk-status-mode-map (kbd "?") 'svk-status-toggle-hide-unknown)
  (define-key svk-status-mode-map (kbd "_") 'svk-status-toggle-hide-unmodified)
  (define-key svk-status-mode-map (kbd "a") 'svk-status-add-file)
  (define-key svk-status-mode-map (kbd "A") 'svk-status-add-file-recursively)
  (define-key svk-status-mode-map (kbd "+") 'svk-status-make-directory)
  (define-key svk-status-mode-map (kbd "R") 'svk-status-mv)
  (define-key svk-status-mode-map (kbd "D") 'svk-status-rm)
  (define-key svk-status-mode-map (kbd "c") 'svk-status-commit)
  (define-key svk-status-mode-map (kbd "M-c") 'svk-status-cleanup)
  (define-key svk-status-mode-map (kbd "U") 'svk-status-update-cmd)
  (define-key svk-status-mode-map (kbd "M-u") 'svk-status-update-cmd)
  (define-key svk-status-mode-map (kbd "r") 'svk-status-revert)
  (define-key svk-status-mode-map (kbd "l") 'svk-status-show-svk-log)
  (define-key svk-status-mode-map (kbd "i") 'svk-status-info)
  (define-key svk-status-mode-map (kbd "b") 'svk-status-blame)
  (define-key svk-status-mode-map (kbd "=") 'svk-status-show-svk-diff)
  ;; [(control ?=)] is unreachable on TTY, but you can use "*u" instead.
  ;; (Is the "u" mnemonic for something?)
  (define-key svk-status-mode-map (kbd "C-=") 'svk-status-show-svk-diff-for-marked-files)
  (define-key svk-status-mode-map (kbd "~") 'svk-status-get-specific-revision)
  (define-key svk-status-mode-map (kbd "E") 'svk-status-ediff-with-revision)

  (define-key svk-status-mode-map (kbd "C-n") 'svk-status-next-line)
  (define-key svk-status-mode-map (kbd "C-p") 'svk-status-previous-line)
  (define-key svk-status-mode-map (kbd "n") 'svk-status-next-line)
  (define-key svk-status-mode-map (kbd "p") 'svk-status-previous-line)
  (define-key svk-status-mode-map (kbd "<down>") 'svk-status-next-line)
  (define-key svk-status-mode-map (kbd "<up>") 'svk-status-previous-line)
  (define-key svk-status-mode-map (kbd "C-x C-j") 'svk-status-dired-jump)
  (define-key svk-status-mode-map [down-mouse-3] 'svk-status-popup-menu)
  (setq svk-status-mode-mark-map (make-sparse-keymap))
  (define-key svk-status-mode-map (kbd "*") svk-status-mode-mark-map)
  (define-key svk-status-mode-mark-map (kbd "!") 'svk-status-unset-all-usermarks)
  (define-key svk-status-mode-mark-map (kbd "?") 'svk-status-mark-unknown)
  (define-key svk-status-mode-mark-map (kbd "A") 'svk-status-mark-added)
  (define-key svk-status-mode-mark-map (kbd "M") 'svk-status-mark-modified)
  (define-key svk-status-mode-mark-map (kbd "D") 'svk-status-mark-deleted)
  (define-key svk-status-mode-mark-map (kbd "*") 'svk-status-mark-changed)
  (define-key svk-status-mode-mark-map (kbd "u") 'svk-status-show-svk-diff-for-marked-files))
(when (not svk-status-mode-property-map)
  (setq svk-status-mode-property-map (make-sparse-keymap))
  (define-key svk-status-mode-property-map (kbd "l") 'svk-status-property-list)
  (define-key svk-status-mode-property-map (kbd "s") 'svk-status-property-set)
  (define-key svk-status-mode-property-map (kbd "d") 'svk-status-property-delete)
  (define-key svk-status-mode-property-map (kbd "e") 'svk-status-property-edit-one-entry)
  (define-key svk-status-mode-property-map (kbd "i") 'svk-status-property-ignore-file)
  (define-key svk-status-mode-property-map (kbd "I") 'svk-status-property-ignore-file-extension)
  ;; XEmacs 21.4.15 on TTY (vt420) converts `C-i' to `TAB',
  ;; which [(control ?i)] won't match.  Handle it separately.
  ;; On GNU Emacs, the following two forms bind the same key,
  ;; reducing clutter in `where-is'.
  (define-key svk-status-mode-property-map [(control ?i)] 'svk-status-property-edit-svn-ignore)
  (define-key svk-status-mode-property-map (kbd "TAB") 'svk-status-property-edit-svn-ignore)
  (define-key svk-status-mode-property-map (kbd "k") 'svk-status-property-set-keyword-list)
  (define-key svk-status-mode-property-map (kbd "y") 'svk-status-property-set-eol-style)
  (define-key svk-status-mode-property-map (kbd "x") 'svk-status-property-set-executable)
  ;; TODO: Why is `svk-status-select-line' in `svk-status-mode-property-map'?
  (define-key svk-status-mode-property-map (kbd "RET") 'svk-status-select-line)
  (define-key svk-status-mode-map (kbd "P") svk-status-mode-property-map))
(when (not svk-status-mode-extension-map)
  (setq svk-status-mode-extension-map (make-sparse-keymap))
  (define-key svk-status-mode-extension-map (kbd "v") 'svk-status-resolved)
  (define-key svk-status-mode-extension-map (kbd "X") 'svk-status-resolve-conflicts)
  (define-key svk-status-mode-extension-map (kbd "e") 'svk-status-export)
  (define-key svk-status-mode-map (kbd "X") svk-status-mode-extension-map))
(when (not svk-status-mode-options-map)
  (setq svk-status-mode-options-map (make-sparse-keymap))
  (define-key svk-status-mode-options-map (kbd "s") 'svk-status-save-state)
  (define-key svk-status-mode-options-map (kbd "l") 'svk-status-load-state)
  (define-key svk-status-mode-options-map (kbd "x") 'svk-status-toggle-sort-status-buffer)
  (define-key svk-status-mode-options-map (kbd "f") 'svk-status-toggle-display-full-path)
  (define-key svk-status-mode-options-map (kbd "t") 'svk-status-set-trac-project-root)
  (define-key svk-status-mode-options-map (kbd "n") 'svk-status-set-module-name)
  (define-key svk-status-mode-map (kbd "O") svk-status-mode-options-map))
(when (not svk-status-mode-trac-map)
  (setq svk-status-mode-trac-map (make-sparse-keymap))
  (define-key svk-status-mode-trac-map (kbd "t") 'svk-trac-browse-timeline)
  (define-key svk-status-mode-map (kbd "T") svk-status-mode-trac-map))

(easy-menu-define svk-status-mode-menu svk-status-mode-map
  "'svk-status-mode' menu"
  '("SVK"
    ["svk status" svk-status-update t]
    ["svk update" svk-status-update-cmd t]
    ["svk commit" svk-status-commit t]
    ["svk log" svk-status-show-svk-log t]
    ["svk info" svk-status-info t]
    ["svk blame" svk-status-blame t]
    ("Diff"
     ["svk diff current file" svk-status-show-svk-diff t]
     ["svk diff marked files" svk-status-show-svk-diff-for-marked-files t]
     ["svk ediff current file" svk-status-ediff-with-revision t]
     ["svk resolve conflicts" svk-status-resolve-conflicts]
     )
    ["svk cat ..." svk-status-get-specific-revision t]
    ["svk add" svk-status-add-file t]
    ["svk add recursively" svk-status-add-file-recursively t]
    ["svk mkdir..." svk-status-make-directory t]
    ["svk mv..." svk-status-mv t]
    ["svk rm..." svk-status-rm t]
    ["svk export..." svk-status-export t]
    ["Up Directory" svk-status-examine-parent t]
    ["Elide Directory" svk-status-toggle-elide t]
    ["svk revert" svk-status-revert t]
    ["svk resolved" svk-status-resolved t]
    ["svk cleanup" svk-status-cleanup t]
    ["Show Process Buffer" svk-status-show-process-buffer t]
    ("Property"
     ["svk proplist" svk-status-property-list t]
     ["Set Multiple Properties..." svk-status-property-set t]
     ["Edit One Property..." svk-status-property-edit-one-entry t]
     ["svk propdel..." svk-status-property-delete t]
     "---"
     ["svn:ignore File..." svk-status-property-ignore-file t]
     ["svn:ignore File Extension..." svk-status-property-ignore-file-extension t]
     ["Edit svn:ignore Property" svk-status-property-edit-svn-ignore t]
     "---"
     ["Edit svn:keywords List" svk-status-property-set-keyword-list t]
     ["Select svn:eol-style" svk-status-property-set-eol-style t]
     ["Set svn:executable" svk-status-property-set-executable t]
     )
    ("Options"
     ["Save Options" svk-status-save-state t]
     ["Load Options" svk-status-load-state t]
     ["Set Trac project root" svk-status-set-trac-project-root t]
     ["Set Short module name" svk-status-set-module-name t]
     ["Toggle sorting of *svk-status* buffer" svk-status-toggle-sort-status-buffer
      :style toggle :selected svk-status-sort-status-buffer]
     ["Toggle display of full path names" svk-status-toggle-display-full-path
      :style toggle :selected svk-status-display-full-path]
     )
    ("Trac"
     ["Browse timeline" svk-trac-browse-timeline t]
     ["Set Trac project root" svk-status-set-trac-project-root t]
     )
    "---"
    ["Edit Next SVK Cmd Line" svk-status-toggle-edit-cmd-flag t]
    ["Work Directory History..." svk-status-use-history t]
    ("Mark / Unmark"
     ["Mark" svk-status-set-user-mark t]
     ["Unmark" svk-status-unset-user-mark t]
     ["Unmark all" svk-status-unset-all-usermarks t]
     "---"
     ["Mark/Unmark unknown" svk-status-mark-unknown t]
     ["Mark/Unmark added" svk-status-mark-added t]
     ["Mark/Unmark modified" svk-status-mark-modified t]
     ["Mark/Unmark deleted" svk-status-mark-deleted t]
     ["Mark/Unmark modified/added/deleted" svk-status-mark-changed t]
     )
    ["Hide Unknown" svk-status-toggle-hide-unknown
     :style toggle :selected svk-status-hide-unknown]
    ["Hide Unmodified" svk-status-toggle-hide-unmodified
     :style toggle :selected svk-status-hide-unmodified]
    ))


(defun svk-status-popup-menu (event)
  (interactive "e")
  (mouse-set-point event)
  (let* ((line-info (svk-status-get-line-information))
         (name (svk-status-line-info->filename line-info)))
    (when line-info
      (easy-menu-define svk-status-actual-popup-menu nil nil
        (list name
               ["svk diff" svk-status-show-svk-diff t]
               ["svk commit" svk-status-commit t]
               ["svk log" svk-status-show-svk-log t]
               ["svk info" svk-status-info t]
               ["svk blame" svk-status-blame t]))
      (svk-status-face-set-temporary-during-popup
       'svk-status-marked-popup-face (line-beginning-position) (line-end-position)
       svk-status-actual-popup-menu))))

(defun svk-status-face-set-temporary-during-popup (face begin end menu &optional prefix)
  "Put FACE on BEGIN and END in the buffer during Popup MENU.
PREFIX is passed to `popup-menu'."
  (let (o)
    (unwind-protect
        (progn
          (setq o (make-overlay begin end))
          (overlay-put o 'face face)
          (sit-for 0)
          (popup-menu menu prefix))
      (delete-overlay o))))

(defun svk-status-mode ()
  "Major mode used by psvk.el to display the output of \"svk status\".

The Output has the following format:
  FPH BASE CMTD Author   em File
F = Filemark
P = Property mark
H = History mark
BASE = local base revision
CMTD = last committed revision
Author = author of change
em = \"**\" or \"(Update Available)\" [see `svk-status-short-mod-flag-p']
     if file can be updated
File = path/filename

The following keys are defined:
\\{svk-status-mode-map}"
  (interactive)
  (kill-all-local-variables)

  (use-local-map svk-status-mode-map)
  (easy-menu-add svk-status-mode-menu)

  (setq major-mode 'svk-status-mode)
  (setq mode-name "svk-status")
  (setq mode-line-process 'svk-status-mode-line-process)
  (let ((view-read-only nil))
    (toggle-read-only 1)))

(defun svk-status-update-mode-line ()
  (setq svk-status-mode-line-process
        (concat svk-status-mode-line-process-edit-flag svk-status-mode-line-process-status))
  (force-mode-line-update))

(defun svk-status-bury-buffer (arg)
  "Bury the buffers used by psvk.el
Currently this is:
  `svk-status-buffer-name'
  *svk-log-edit*
  *svk-property-edit*
  *svk-log*
  *svk-process*
When called with a prefix argument, ARG, switch back to the window configuration that was
in use before `svk-status' was called."
  (interactive "P")
  (cond (arg
         (when svk-status-initial-window-configuration
           (set-window-configuration svk-status-initial-window-configuration)))
        (t
         (let ((bl '("*svk-log-edit*" "*svk-property-edit*" "*svk-log*" "*svk-process*")))
           (while bl
             (when (get-buffer (car bl))
               (bury-buffer (car bl)))
             (setq bl (cdr bl)))
           (when (string= (buffer-name) svk-status-buffer-name)
             (bury-buffer))))))

(defun svk-status-find-files ()
  "Open selected file(s) for editing.
See `svk-status-marked-files' for what counts as selected."
  (interactive)
  (let ((fnames (mapcar 'svk-status-line-info->full-path (svk-status-marked-files))))
    (mapc 'find-file fnames)))


(defun svk-status-find-file-other-window ()
  "Open the file in the other window for editing."
  (interactive)
  (svk-status-ensure-cursor-on-file)
  (find-file-other-window (svk-status-line-info->filename
                           (svk-status-get-line-information))))

(defun svk-status-view-file-other-window ()
  "Open the file in the other window for viewing."
  (interactive)
  (svk-status-ensure-cursor-on-file)
  (view-file-other-window (svk-status-line-info->filename
                           (svk-status-get-line-information))))

(defun svk-status-find-file-or-examine-directory ()
  "If point is on a directory, run `svk-status' on that directory.
Otherwise run `find-file'."
  (interactive)
  (svk-status-ensure-cursor-on-file)
  (let ((line-info (svk-status-get-line-information)))
    (if (svk-status-line-info->directory-p line-info)
        (svk-status (svk-status-line-info->full-path line-info))
      (find-file (svk-status-line-info->filename line-info)))))

(defun svk-status-examine-parent ()
  "Run `svk-status' on the parent of the current directory."
  (interactive)
  (svk-status (expand-file-name "../")))

(defun svk-status-mouse-find-file-or-examine-directory (event)
  "Move point to where EVENT occurred, and do `svk-status-find-file-or-examine-directory'
EVENT could be \"mouse clicked\" or similar."
  (interactive "e")
  (mouse-set-point event)
  (svk-status-find-file-or-examine-directory))

(defun svk-status-line-info->ui-status (line-info)
  "Return the ui-status structure of LINE-INFO.
See `svk-status-make-ui-status' for information about the ui-status."
  (nth 0 line-info))

(defun svk-status-line-info->has-usermark (line-info) (nth 0 (nth 0 line-info)))
(defun svk-status-line-info->user-elide (line-info) (nth 1 (nth 0 line-info)))

(defun svk-status-line-info->filemark (line-info) (nth 1 line-info))
(defun svk-status-line-info->propmark (line-info) (nth 2 line-info))
(defun svk-status-line-info->filename (line-info) (nth 3 line-info))
(defun svk-status-line-info->filename-nondirectory (line-info)
  (file-name-nondirectory (svk-status-line-info->filename line-info)))
(defun svk-status-line-info->localrev (line-info)
  (if (>= (nth 4 line-info) 0)
      (nth 4 line-info)
    nil))
(defun svk-status-line-info->lastchangerev (line-info)
  "Return the last revision in which LINE-INFO was modified."
  (let ((l (nth 5 line-info)))
    (if (and l (>= l 0))
        l
      nil)))
(defun svk-status-line-info->author (line-info) (nth 6 line-info))
(defun svk-status-line-info->update-available (line-info)
  "Return whether LINE-INFO is out of date.
In other words, whether there is a newer version available in the
repository than the working copy."
  (nth 7 line-info))
(defun svk-status-line-info->locked (line-info)
  "Return whether LINE-INFO represents a locked file.
This is column three of the `svk status' output.
The result will be nil or \"L\".
\(A file becomes locked when an operation is interupted; run \\[svk-status-cleanup]'
to unlock it.\)"
  (nth 8 line-info))
(defun svk-status-line-info->historymark (line-info)
  "Mark from column four of output from `svk status'.
This will be nil unless the file is scheduled for addition with
history, when it will be \"+\"."
  (nth 9 line-info))
(defun svk-status-line-info->switched (line-info)
  "Return whether LINE-INFO is switched relative to its parent.
This is column five of the output from `svk status'.
The result will be nil or \"S\"."
  (nth 10 line-info))

(defun svk-status-line-info->is-visiblep (line-info)
  (not (or (svk-status-line-info->hide-because-unknown line-info)
           (svk-status-line-info->hide-because-unmodified line-info)
           (svk-status-line-info->hide-because-user-elide line-info))))

(defun svk-status-line-info->hide-because-unknown (line-info)
  (and svk-status-hide-unknown
       (eq (svk-status-line-info->filemark line-info) ??)))

(defun svk-status-line-info->hide-because-unmodified (line-info)
  ;;(message " %S %S %S %S - %s" svk-status-hide-unmodified (svk-status-line-info->propmark line-info) ?_
  ;;         (svk-status-line-info->filemark line-info) (svk-status-line-info->filename line-info))
  (and svk-status-hide-unmodified
       (and (or (eq (svk-status-line-info->filemark line-info) ?_)
                (eq (svk-status-line-info->filemark line-info) ? ))
            (or (eq (svk-status-line-info->propmark line-info) ?_)
                (eq (svk-status-line-info->propmark line-info) ? )
                (eq (svk-status-line-info->propmark line-info) nil)))))

(defun svk-status-line-info->hide-because-user-elide (line-info)
  (eq (svk-status-line-info->user-elide line-info) t))

(defun svk-status-line-info->show-user-elide-continuation (line-info)
  (eq (svk-status-line-info->user-elide line-info) 'directory))

;; modify the line-info
(defun svk-status-line-info->set-filemark (line-info value)
  (setcar (nthcdr 1 line-info) value))

(defun svk-status-line-info->set-propmark (line-info value)
  (setcar (nthcdr 2 line-info) value))

(defun svk-status-line-info->set-localrev (line-info value)
  (setcar (nthcdr 4 line-info) value))

(defun svk-status-line-info->set-lastchangerev (line-info value)
  (setcar (nthcdr 5 line-info) value))

(defun svk-status-copy-filename-as-kill (arg)
  "Copy the actual file name to the kill-ring.
When called with the prefix argument 0, use the full path name."
  (interactive "P")
  (let ((str (if (eq arg 0)
                 (svk-status-line-info->full-path (svk-status-get-line-information))
               (svk-status-line-info->filename (svk-status-get-line-information)))))
    (kill-new str)
    (message "Copied %s" str)))

(defun svk-status-toggle-elide ()
  (interactive)
  (let ((st-info svk-status-info)
        (fname)
        (test (svk-status-line-info->filename (svk-status-get-line-information)))
        (len-test)
        (len-fname)
        (new-elide-mark t)
        (elide-mark))
    (if (member test svk-status-elided-list)
        (setq svk-status-elided-list (delete test svk-status-elided-list))
      (add-to-list 'svk-status-elided-list test))
    (when (string= test ".")
      (setq test ""))
    (setq len-test (length test))
    (while st-info
      (setq fname (svk-status-line-info->filename (car st-info)))
      (setq len-fname (length fname))
      (when (and (>= len-fname len-test)
                 (string= (substring fname 0 len-test) test))
        (setq elide-mark new-elide-mark)
        (when (or (string= fname ".")
                  (and (= len-fname len-test) (svk-status-line-info->directory-p (car st-info))))
          (message "Elided directory %s and all its files." fname)
          (setq new-elide-mark (not (svk-status-line-info->user-elide (car st-info))))
          (setq elide-mark (if new-elide-mark 'directory nil)))
        ;;(message "elide-mark: %S member: %S" elide-mark (member fname svk-status-elided-list))
        (when (and (member fname svk-status-elided-list) (not elide-mark))
          (setq svk-status-elided-list (delete fname svk-status-elided-list)))
        (setcar (nthcdr 1 (svk-status-line-info->ui-status (car st-info))) elide-mark))
      (setq st-info (cdr st-info))))
  ;;(message "svk-status-elided-list: %S" svk-status-elided-list)
  (svk-status-update-buffer))

(defun svk-status-apply-elide-list ()
  "Elide files/directories according to `svk-status-elided-list'."
  (interactive)
  (let ((st-info svk-status-info)
        (fname)
        (len-fname)
        (test)
        (len-test)
        (elided-list)
        (elide-mark))
    (while st-info
      (setq fname (svk-status-line-info->filename (car st-info)))
      (setq len-fname (length fname))
      (setq elided-list svk-status-elided-list)
      (setq elide-mark nil)
      (while elided-list
        (setq test (car elided-list))
        (when (string= test ".")
          (setq test ""))
        (setq len-test (length test))
        (when (and (>= len-fname len-test)
                   (string= (substring fname 0 len-test) test))
          (setq elide-mark t)
          (when (or (string= fname ".")
                    (and (= len-fname len-test) (svk-status-line-info->directory-p (car st-info))))
            (setq elide-mark 'directory)))
        (setq elided-list (cdr elided-list)))
      ;;(message "fname: %s elide-mark: %S" fname elide-mark)
      (setcar (nthcdr 1 (svk-status-line-info->ui-status (car st-info))) elide-mark)
      (setq st-info (cdr st-info))))
  (svk-status-update-buffer))

(defun svk-status-update-with-command-list (cmd-list)
  (save-excursion
    (set-buffer svk-status-buffer-name)
    (let ((st-info)
          (found)
          (action)
          (fname (svk-status-line-info->filename (svk-status-get-line-information)))
          (fname-pos (point))
          (column (current-column)))
      (setq cmd-list (sort cmd-list '(lambda (item1 item2) (string-lessp (car item1) (car item2)))))
      (while cmd-list
        (unless st-info (setq st-info svk-status-info))
        ;;(message "%S" (caar cmd-list))
        (setq found nil)
        (while (and (not found) st-info)
          (setq found (string= (caar cmd-list) (svk-status-line-info->filename (car st-info))))
          ;;(message "found: %S" found)
          (unless found (setq st-info (cdr st-info))))
        (unless found
          (message "continue to search for %s" (caar cmd-list))
          (setq st-info svk-status-info)
          (while (and (not found) st-info)
            (setq found (string= (caar cmd-list) (svk-status-line-info->filename (car st-info))))
            (unless found (setq st-info (cdr st-info)))))
        (if found
            ;;update the info line
            (progn
              (setq action (cadar cmd-list))
              ;;(message "found %s, action: %S" (caar cmd-list) action)
              (svk-status-annotate-status-buffer-entry action (car st-info)))
          (message "did not find %s" (caar cmd-list)))
        (setq cmd-list (cdr cmd-list)))
      (if fname
          (progn
            (goto-char fname-pos)
            (svk-status-goto-file-name fname)
            (goto-char (+ column (svk-point-at-bol))))
        (goto-char (+ (next-overlay-change (point-min)) svk-status-default-column))))))

(defun svk-status-annotate-status-buffer-entry (action line-info)
  (let ((tag-string))
    (svk-status-goto-file-name (svk-status-line-info->filename line-info))
    (when (and (member action '(committed added))
               svk-status-commit-rev-number)
      (svk-status-line-info->set-localrev line-info svk-status-commit-rev-number)
      (svk-status-line-info->set-lastchangerev line-info svk-status-commit-rev-number))
    (cond ((equal action 'committed)
           (setq tag-string " <committed>"))
          ((equal action 'added)
           (setq tag-string " <added>"))
          ((equal action 'deleted)
           (setq tag-string " <deleted>"))
          ((equal action 'added-wc)
           (svk-status-line-info->set-filemark line-info ?A)
           (svk-status-line-info->set-localrev line-info 0))
          ((equal action 'deleted-wc)
           (svk-status-line-info->set-filemark line-info ?D))
          (t
           (error "Unknown action '%s for %s" action (svk-status-line-info->filename line-info))))
    (when tag-string
      (svk-status-line-info->set-filemark line-info ? )
      (svk-status-line-info->set-propmark line-info ? ))
    (let ((buffer-read-only nil))
      (delete-region (svk-point-at-bol) (svk-point-at-eol))
      (svk-insert-line-in-status-buffer line-info)
      (backward-char 1)
      (when tag-string
        (insert tag-string))
      (delete-char 1))))



;; (svn-status-update-with-command-list '(("++ideas" committed) ("a.txt" committed) ("alf")))
;; (svn-status-update-with-command-list (svn-status-parse-commit-output))


; (defun svn-status-parse-commit-output ()
;   "Parse the output of svn commit.
; Return a list that is suitable for `svn-status-update-with-command-list'"
;   (save-excursion
;     (set-buffer "*svn-process*")
;     (let ((action)
;           (name)
;           (skip)
;           (result))
;       (goto-char (point-min))
;       (setq svn-status-commit-rev-number nil)
;       (setq skip nil) ; set to t whenever we find a line not about a committed file
;       (while (< (point) (point-max))
;         (cond ((= (svn-point-at-eol) (svn-point-at-bol)) ;skip blank lines
;                (setq skip t))
;               ((looking-at "Sending")
;                (setq action 'committed))
;               ((looking-at "Adding")
;                (setq action 'added))
;               ((looking-at "Deleting")
;                (setq action 'deleted))
;               ((looking-at "Transmitting file data")
;                (setq skip t))
;               ((looking-at "Committed revision \\([0-9]+\\)")
;                (setq svn-status-commit-rev-number
;                      (string-to-number (svn-match-string-no-properties 1)))
;                (setq skip t))
;               (t ;; this should never be needed(?)
;                (setq action 'unknown)))
;         (unless skip                                ;found an interesting line
;           (forward-char 15)
;           (when svn-status-operated-on-dot
;             ;; when the commit used . as argument, delete the trailing directory
;             ;; from the svn output
;             (search-forward "/" nil t))
;           (setq name (buffer-substring-no-properties (point) (svn-point-at-eol)))
;           (setq result (cons (list name action)
;                              result))
;           (setq skip nil))
;         (forward-line 1))
;       result)))
;;(svn-status-parse-commit-output)
;;(svn-status-annotate-status-buffer-entry)

(defun svk-status-parse-ar-output ()
  "Parse the output of svk add|remove.
Return a list that is suitable for `svk-status-update-with-command-list'"
  (save-excursion
    (set-buffer "*svk-process*")
    (let ((action)
          (name)
          (skip)
          (result))
      (goto-char (point-min))
      (while (< (point) (point-max))
        (cond ((= (svk-point-at-eol) (svk-point-at-bol)) ;skip blank lines
               (setq skip t))
              ((looking-at "A")
               (setq action 'added-wc))
              ((looking-at "D")
               (setq action 'deleted-wc))
              (t ;; this should never be needed(?)
               (setq action 'unknown)))
        (unless skip ;found an interesting line
          (forward-char 4)
          (setq name (buffer-substring-no-properties (point) (svk-point-at-eol)))
          (setq result (cons (list name action)
                             result))
          (setq skip nil))
        (forward-line 1))
      result)))
;;(svn-status-parse-ar-output)
;; (svn-status-update-with-command-list (svn-status-parse-ar-output))

(defun svk-status-line-info->directory-p (line-info)
  "Return t if LINE-INFO refers to a directory, nil otherwise.
Symbolic links to directories count as directories (see `file-directory-p')."
  (file-directory-p (svk-status-line-info->filename line-info)))

(defun svk-status-line-info->full-path (line-info)
  "Return the full path of the file represented by LINE-INFO."
  (expand-file-name
   (svk-status-line-info->filename line-info)))

;;Not convinced that this is the fastest way, but...
(defun svk-status-count-/ (string)
  "Return number of \"/\"'s in STRING."
  (let ((n 0)
        (last 0))
    (while (setq last (string-match "/" string (1+ last)))
      (setq n (1+ n)))
    n))

(defun svk-insert-line-in-status-buffer (line-info)
  "Format LINE-INFO and insert the result in the current buffer."
  (let ((usermark (if (svk-status-line-info->has-usermark line-info) "*" " "))
        (update-available (if (svk-status-line-info->update-available line-info)
                              (svk-add-face (if svk-status-short-mod-flag-p
                                                "** "
                                              " (Update Available)")
                                            'svk-status-update-available-face)
                            (if svk-status-short-mod-flag-p "   " "")))
        (filename  ;; <indentation>file or /path/to/file
                     (concat
                      (if (or svk-status-display-full-path
                              svk-status-hide-unmodified)
                          (svk-add-face
                           (let ((dir-name (file-name-as-directory
                                            (svk-status-line-info->directory-containing-line-info
                                             line-info nil))))
                             (if (and (<= 2 (length dir-name))
                                      (= ?. (aref dir-name 0))
                                      (= ?/ (aref dir-name 1)))
                                 (substring dir-name 2)
                               dir-name))
                           'svk-status-directory-face)
                        ;; showing all files, so add indentation
                        (make-string (* 2 (svk-status-count-/
                                           (svk-status-line-info->filename line-info)))
                                     32))
                      (svk-status-choose-face-to-add
                       (svk-status-line-info->directory-p line-info)
                       (svk-status-line-info->filename-nondirectory line-info)
                       'svk-status-directory-face
                       'svk-status-filename-face)))
        (elide-hint (if (svk-status-line-info->show-user-elide-continuation line-info) " ..." "")))
    (svk-puthash (svk-status-line-info->filename line-info)
                 (point)
                 svk-status-filename-to-buffer-position-cache)
    (insert (svk-status-maybe-add-face
             (svk-status-line-info->has-usermark line-info)
             (concat usermark
                     (format svk-status-line-format
                             (svk-status-line-info->filemark line-info)
                             (or (svk-status-line-info->propmark line-info) ? )
                             (or (svk-status-line-info->historymark line-info) ? )
                             (or (svk-status-line-info->localrev line-info) "")
                             (or (svk-status-line-info->lastchangerev line-info) "")
                             (svk-status-line-info->author line-info))
                     (if svk-status-short-mod-flag-p update-available filename)
                     (if svk-status-short-mod-flag-p filename update-available)
                     (svk-status-maybe-add-string (svk-status-line-info->locked line-info)
                                                  " [ LOCKED ]" 'svk-status-locked-face)
                     (svk-status-maybe-add-string (svk-status-line-info->switched line-info)
                                                  " (switched)" 'svk-status-switched-face)
                     elide-hint)
             'svk-status-marked-face)
            "\n")))

(defun svk-status-update-buffer ()
  "Update the `svk-status-buffer-name' buffer, using `svk-status-info'."
  (interactive)
  ;(message "buffer-name: %s" (buffer-name))
  (unless (string= (buffer-name) svk-status-buffer-name)
    (set-buffer svk-status-buffer-name))
  (svk-status-mode)
  (let ((st-info svk-status-info)
        (buffer-read-only nil)
        (start-pos)
        (overlay)
        (unmodified-count 0)    ;how many unmodified files are hidden
        (unknown-count 0)       ;how many unknown files are hidden
        (custom-hide-count 0)   ;how many files are hidden via svk-status-custom-hide-function
        (marked-count 0)        ;how many files are elided
        (user-elide-count 0)
        (fname (svk-status-line-info->filename (svk-status-get-line-information)))
        (fname-pos (point))
        (header-line-string)
        (column (current-column)))
    (delete-region (point-min) (point-max))
    (insert "\n")
    ;; Insert all files and directories
    (while st-info
      (setq start-pos (point))
      (cond ((svk-status-line-info->has-usermark (car st-info))
             ;; Show a marked file always
             (svk-insert-line-in-status-buffer (car st-info)))
            ((svk-status-line-info->update-available (car st-info))
             (svk-insert-line-in-status-buffer (car st-info)))
            ((and svk-status-custom-hide-function
                  (apply svk-status-custom-hide-function (list (car st-info))))
             (setq custom-hide-count (1+ custom-hide-count)))
            ((svk-status-line-info->hide-because-user-elide (car st-info))
             (setq user-elide-count (1+ user-elide-count)))
            ((svk-status-line-info->hide-because-unknown (car st-info))
             (setq unknown-count (1+ unknown-count)))
            ((svk-status-line-info->hide-because-unmodified (car st-info))
             (setq unmodified-count (1+ unmodified-count)))
            (t
             (svk-insert-line-in-status-buffer (car st-info))))
      (when (svk-status-line-info->has-usermark (car st-info))
        (setq marked-count (+ marked-count 1)))
      (setq overlay (make-overlay start-pos (point)))
      (overlay-put overlay 'svk-info (car st-info))
      (setq st-info (cdr st-info)))
    ;; Insert status information at the buffer beginning
    (goto-char (point-min))
    (insert (format "svk status for directory %s%s\n"
                    default-directory
                    (if svk-status-head-revision (format " (status against revision: %s)"
                                                         svk-status-head-revision)
                      "")))
    (when svk-status-module-name
      (insert (format "Project name: %s\n" svk-status-module-name)))
    (when svk-status-base-info
      (insert (concat "Repository: " (svk-status-base-info->url) "\n")))
    (when svk-status-hide-unknown
      (insert
       (format "%d Unknown file(s) are hidden - press `?' to toggle hiding\n"
               unknown-count)))
    (when svk-status-hide-unmodified
      (insert
       (format "%d Unmodified file(s) are hidden - press `_' to toggle hiding\n"
               unmodified-count)))
    (when (> custom-hide-count 0)
      (insert
       (format "%d file(s) are hidden via the svk-status-custom-hide-function\n"
               custom-hide-count)))
    (when (> user-elide-count 0)
      (insert (format "%d file(s) elided\n" user-elide-count)))
    (insert (format "%d file(s) marked\n" marked-count))
    (setq header-line-string (concat (format svk-status-line-format
                                             70 80 72 "BASE" "CMTD" "Author")
                                     (if svk-status-short-mod-flag-p "em " "")
                                     "File"))
    (cond ((eq svk-status-use-header-line t)
           (setq header-line-format (concat "    " header-line-string)))
          ((eq svk-status-use-header-line 'inline)
           (insert "\n " header-line-string "\n")))
    (setq svk-start-of-file-list-line-number (+ (count-lines (point-min) (point)) 1))
    (if fname
        (progn
          (goto-char fname-pos)
          (svk-status-goto-file-name fname)
          (goto-char (+ column (svk-point-at-bol))))
      (goto-char (+ (next-overlay-change (point-min)) svk-status-default-column)))))

(defun svk-status-parse-info (arg)
  "Parse the svk info output for the base directory.
Show the repository url after this call in the `svk-status-buffer-name' buffer.
When called with the prefix argument 0, reset the information to nil.
This hides the repository information again.

When ARG is t, don't update the svk status buffer. This is useful for
non-interactive use."
  (interactive "P")
  (if (eq arg 0)
      (setq svk-status-base-info nil)
    (svk-run-svk nil t 'parse-info "info" ".")
    (svk-status-parse-info-result))
  (unless (eq arg t)
    (svk-status-update-buffer)))

(defun svk-status-parse-info-result ()
  (let ((url))
    (save-excursion
      (set-buffer "*svk-process*")
      (goto-char (point-min))
      (let ((case-fold-search t))
        (search-forward "Depot Path: "))
      (setq url (buffer-substring-no-properties (point) (svk-point-at-eol))))
    (setq svk-status-base-info `((url ,url)))))

(defun svk-status-base-info->url ()
  (if svk-status-base-info
      (cadr (assoc 'url svk-status-base-info))
    ""))

(defun svk-status-toggle-edit-cmd-flag (&optional reset)
  (interactive)
  (cond ((or reset (eq svk-status-edit-svk-command 'sticky))
         (setq svk-status-edit-svk-command nil))
        ((eq svk-status-edit-svk-command nil)
         (setq svk-status-edit-svk-command t))
        ((eq svk-status-edit-svk-command t)
         (setq svk-status-edit-svk-command 'sticky)))
  (cond ((eq svk-status-edit-svk-command t)
         (setq svk-status-mode-line-process-edit-flag " EditCmd"))
        ((eq svk-status-edit-svk-command 'sticky)
         (setq svk-status-mode-line-process-edit-flag " EditCmd#"))
        (t
         (setq svk-status-mode-line-process-edit-flag "")))
  (svk-status-update-mode-line))

(defun svk-status-goto-root-or-return ()
  "Bounce point between the root (\".\") and the current line."
  (interactive)
  (if (string= (svk-status-line-info->filename (svk-status-get-line-information)) ".")
      (when svk-status-root-return-info
        (svk-status-goto-file-name
         (svk-status-line-info->filename svk-status-root-return-info)))
    (setq svk-status-root-return-info (svk-status-get-line-information))
    (svk-status-goto-file-name ".")))

(defun svk-status-next-line (nr-of-lines)
  (interactive "p")
  (next-line nr-of-lines)
  (when (svk-status-get-line-information)
    (goto-char (+ (svk-point-at-bol) svk-status-default-column))))

(defun svk-status-previous-line (nr-of-lines)
  (interactive "p")
  (previous-line nr-of-lines)
  (when (svk-status-get-line-information)
    (goto-char (+ (svk-point-at-bol) svk-status-default-column))))

(defun svk-status-dired-jump ()
  "Jump to a dired buffer, containing the file at point."
  (interactive)
  (let* ((line-info (svk-status-get-line-information))
         (file-full-path (svk-status-line-info->full-path line-info)))
    (let ((default-directory
            (file-name-as-directory
             (expand-file-name (svk-status-line-info->directory-containing-line-info line-info t)))))
      (dired-jump))
    (dired-goto-file file-full-path)))

(defun svk-status-possibly-negate-meaning-of-arg (arg &optional command)
  "Negate arg, if this-command is a member of svk-status-possibly-negate-meaning-of-arg."
  (unless command
    (setq command this-command))
  (if (member command svk-status-negate-meaning-of-arg-commands)
      (not arg)
    arg))

(defun svk-status-update (&optional arg)
  "Run 'svk status -v'.
When called with a prefix argument run 'svk status -vu'."
  (interactive "P")
  (unless (interactive-p)
    (save-excursion
      (set-buffer "*svk-process*")
      (setq svk-status-update-previous-process-output
            (buffer-substring (point-min) (point-max)))))
  (svk-status default-directory arg))

(defun svk-status-get-line-information ()
  "Find out about the file under point.
The result may be parsed with the various `svk-status-line-info->...' functions."
  (if (eq major-mode 'svk-status-mode)
      (let ((svk-info nil))
        (dolist (overlay (overlays-at (point)))
          (setq svk-info (or svk-info
                             (overlay-get overlay 'svk-info))))
        svk-info)
    ;; different mode, means called not from the *svk-status* buffer
    '((nil nil) 32 nil "." 0 0 "" nil nil nil nil)))


(defun svk-status-get-file-list (use-marked-files)
  "Get either the marked files or the files, where the cursor is on."
  (if use-marked-files
      (svk-status-marked-files)
    (list (svk-status-get-line-information))))

(defun svk-status-get-file-list-names (use-marked-files)
  (mapcar 'svk-status-line-info->filename (svk-status-get-file-list use-marked-files)))

(defun svk-status-select-line ()
  (interactive)
  (let ((info (svk-status-get-line-information)))
    (if info
        (message "%S %S %S" info (svk-status-line-info->hide-because-unknown info)
                                 (svk-status-line-info->hide-because-unmodified info))
      (message "No file on this line"))))

(defun svk-status-ensure-cursor-on-file ()
  (unless (svk-status-get-line-information)
    (error "No file on the current line")))

(defun svk-status-directory-containing-point (allow-self)
  "Find the (full path of) directory containing the file under point.

If ALLOW-SELF and the file is a directory, return that directory,
otherwise return the directory containing the file under point."
  ;;the first `or' below is because s-s-g-l-i returns `nil' if
  ;;point was outside the file list, but we need
  ;;s-s-l-i->f to return a string to add to `default-directory'.
  (let ((line-info (or (svk-status-get-line-information)
                       '(nil nil nil ""))))
    (file-name-as-directory
     (expand-file-name
      (svk-status-line-info->directory-containing-line-info line-info allow-self)))))

(defun svk-status-line-info->directory-containing-line-info (line-info allow-self)
  "Find the directory containing for LINE-INFO.

If ALLOW-SELF is t and LINE-INFO refers to a directory then return the
directory itself, in all other cases find the parent directory"
  (if (and allow-self (svk-status-line-info->directory-p line-info))
      (svk-status-line-info->filename line-info)
    ;;The next `or' is because (file-name-directory "file") returns nil
    (or (file-name-directory (svk-status-line-info->filename line-info))
        ".")))

(defun svk-status-set-user-mark (arg)
  "Set a user mark on the current file or directory.
If the cursor is on a file this file is marked and the cursor advances to the next line.
If the cursor is on a directory all files in this directory are marked.

If this function is called with a prefix argument, only the current line is
marked, even if it is a directory."
  (interactive "P")
  (setq arg (svk-status-possibly-negate-meaning-of-arg arg 'svk-status-set-user-mark))
  (let ((info (svk-status-get-line-information)))
    (if info
        (progn
          (svk-status-apply-usermark t arg)
          (svk-status-next-line 1))
      (message "No file on this line - cannot set a mark"))))

(defun svk-status-unset-user-mark (arg)
  "Remove a user mark on the current file or directory.
If the cursor is on a file, this file is unmarked and the cursor advances to the next line.
If the cursor is on a directory, all files in this directory are unmarked.

If this function is called with a prefix argument, only the current line is
unmarked, even if is a directory."
  (interactive "P")
  (setq arg (svk-status-possibly-negate-meaning-of-arg arg 'svk-status-set-user-mark))
  (let ((info (svk-status-get-line-information)))
    (if info
        (progn
          (svk-status-apply-usermark nil arg)
          (svk-status-next-line 1))
      (message "No file on this line - cannot unset a mark"))))

(defun svk-status-unset-user-mark-backwards ()
  "Remove a user mark from the previous file.
Then move to that line."
  ;; This is consistent with `dired-unmark-backward' and
  ;; `cvs-mode-unmark-up'.
  (interactive)
  (let ((info (save-excursion
                (svk-status-next-line -1)
                (svk-status-get-line-information))))
    (if info
        (progn
          (svk-status-next-line -1)
          (svk-status-apply-usermark nil t))
      (message "No file on previous line - cannot unset a mark"))))

(defun svk-status-apply-usermark (set-mark only-this-line)
  "Do the work for the various marking/unmarking functions."
  (let* ((st-info svk-status-info)
         (mark-count 0)
         (line-info (svk-status-get-line-information))
         (file-name (svk-status-line-info->filename line-info))
         (sub-file-regexp (concat "^" (regexp-quote
                                       (file-name-as-directory file-name))))
         (newcursorpos-fname)
         (i-fname)
         (current-line svk-start-of-file-list-line-number))
    (while st-info
      (when (svk-status-line-info->is-visiblep (car st-info))
        (setq current-line (1+ current-line)))
      (setq i-fname (svk-status-line-info->filename (car st-info)))
      (when (or (string= file-name i-fname)
                (string-match sub-file-regexp i-fname))
        (when (svk-status-line-info->is-visiblep (car st-info))
          (when (or (not only-this-line) (string= file-name i-fname))
            (setq newcursorpos-fname i-fname)
            (unless (eq (car (svk-status-line-info->ui-status (car st-info))) set-mark)
              (setcar (svk-status-line-info->ui-status (car st-info)) set-mark)
              (setq mark-count (+ 1 mark-count))
              (save-excursion
                (let ((buffer-read-only nil))
                  (goto-line current-line)
                  (delete-region (svk-point-at-bol) (svk-point-at-eol))
                  (svk-insert-line-in-status-buffer (car st-info))
                  (delete-char 1)))
              (message "%s %s" (if set-mark "Marked" "Unmarked") i-fname)))))
      (setq st-info (cdr st-info)))
    (svk-status-update-buffer)
    (svk-status-goto-file-name newcursorpos-fname)
    (when (> mark-count 1)
      (message "%s %d files" (if set-mark "Marked" "Unmarked") mark-count))))

(defun svk-status-apply-usermark-checked (check-function set-mark)
  "Mark or unmark files, whether a given function returns t.
The function is called with the line information. Therefore the
svk-status-line-info->* functions can be used in the check."
  (let ((st-info svk-status-info)
        (mark-count 0))
    (while st-info
      (when (apply check-function (list (car st-info)))
        (unless (eq (svk-status-line-info->has-usermark (car st-info)) set-mark)
          (setq mark-count (+ 1 mark-count))
          (message "%s %s"
                   (if set-mark "Marked" "Unmarked")
                   (svk-status-line-info->filename (car st-info))))
        (setcar (svk-status-line-info->ui-status (car st-info)) set-mark))
      (setq st-info (cdr st-info)))
    (svk-status-update-buffer)
    (when (> mark-count 1)
      (message "%s %d files" (if set-mark "Marked" "Unmarked") mark-count))))

(defun svk-status-mark-unknown (arg)
  "Mark all unknown files.
These are the files marked with '?' in the `svk-status-buffer-name' buffer.
If the function is called with a prefix arg, unmark all these files."
  (interactive "P")
  (svk-status-apply-usermark-checked
   '(lambda (info) (eq (svk-status-line-info->filemark info) ??)) (not arg)))

(defun svk-status-mark-added (arg)
  "Mark all added files.
These are the files marked with 'A' in the `svk-status-buffer-name' buffer.
If the function is called with a prefix ARG, unmark all these files."
  (interactive "P")
  (svk-status-apply-usermark-checked
   '(lambda (info) (eq (svk-status-line-info->filemark info) ?A)) (not arg)))

(defun svk-status-mark-modified (arg)
  "Mark all modified files.
These are the files marked with 'M' in the `svk-status-buffer-name' buffer.
If the function is called with a prefix ARG, unmark all these files."
  (interactive "P")
  (svk-status-apply-usermark-checked
   '(lambda (info) (or (eq (svk-status-line-info->filemark info) ?M)
                       (eq (svk-status-line-info->filemark info)
                           svk-status-file-modified-after-save-flag)))
   (not arg)))

(defun svk-status-mark-deleted (arg)
  "Mark all files scheduled for deletion.
These are the files marked with 'D' in the `svk-status-buffer-name' buffer.
If the function is called with a prefix ARG, unmark all these files."
  (interactive "P")
  (svk-status-apply-usermark-checked
   '(lambda (info) (eq (svk-status-line-info->filemark info) ?D)) (not arg)))

(defun svk-status-mark-changed (arg)
  "Mark all files that could be committed.
This means we mark
* all modified files
* all files scheduled for addition
* all files scheduled for deletion

The last two categories include all copied and moved files.
If called with a prefix ARG, unmark all such files."
  (interactive "P")
  (svk-status-mark-added arg)
  (svk-status-mark-modified arg)
  (svk-status-mark-deleted arg))

(defun svk-status-unset-all-usermarks ()
  (interactive)
  (svk-status-apply-usermark-checked '(lambda (info) t) nil))

(defun svk-status-toggle-hide-unknown ()
  (interactive)
  (setq svk-status-hide-unknown (not svk-status-hide-unknown))
  (svk-status-update-buffer))

(defun svk-status-toggle-hide-unmodified ()
  (interactive)
  (setq svk-status-hide-unmodified (not svk-status-hide-unmodified))
  (svk-status-update-buffer))

(defun svk-status-get-file-name-buffer-position (name)
  "Find the buffer position for a file.
If the file is not found, return nil."
  (let ((start-pos (let ((cached-pos (gethash name
                                              svk-status-filename-to-buffer-position-cache)))
                     (when cached-pos
                       (goto-char (previous-overlay-change cached-pos)))
                     (point)))
        (found))
    ;; performance optimization: search from point to end of buffer
    (while (and (not found) (< (point) (point-max)))
      (goto-char (next-overlay-change (point)))
      (when (string= name (svk-status-line-info->filename
                           (svk-status-get-line-information)))
        (setq start-pos (+ (point) svk-status-default-column))
        (setq found t)))
    ;; search from buffer start to point
    (goto-char (point-min))
    (while (and (not found) (< (point) start-pos))
      (goto-char (next-overlay-change (point)))
      (when (string= name (svk-status-line-info->filename
                           (svk-status-get-line-information)))
        (setq start-pos (+ (point) svk-status-default-column))
        (setq found t)))
    (and found start-pos)))

(defun svk-status-goto-file-name (name)
  "Move the cursor the the line that displays NAME."
  (let ((pos (svk-status-get-file-name-buffer-position name)))
    (if pos
        (goto-char pos)
      (svk-status-message 7 "Note: svk-status-goto-file-name: %s not found" name))))

(defun svk-status-find-info-for-file-name (name)
  (let* ((st-info svk-status-info)
         (info))
    (while st-info
      (when (string= name (svk-status-line-info->filename (car st-info)))
        (setq info (car st-info))
        (setq st-info nil)) ; terminate loop
      (setq st-info (cdr st-info)))
    info))

(defun svk-status-marked-files ()
  "Return all files marked by `svk-status-set-user-mark',
or (if no files were marked) the file under point."
  (let* ((st-info svk-status-info)
         (file-list))
    (while st-info
      (when (svk-status-line-info->has-usermark (car st-info))
        (setq file-list (append file-list (list (car st-info)))))
      (setq st-info (cdr st-info)))
    (or file-list
        (if (svk-status-get-line-information)
            (list (svk-status-get-line-information))
          nil))))

(defun svk-status-marked-file-names ()
  (mapcar 'svk-status-line-info->filename (svk-status-marked-files)))

(defun svk-status-some-files-marked-p ()
  "Return non-nil iff a file has been marked by `svk-status-set-user-mark'.
Unlike `svk-status-marked-files', this does not select the file under point
if no files have been marked."
  ;; `some' would be shorter but requires cl-seq at runtime.
  ;; (Because it accepts both lists and vectors, it is difficult to inline.)
  (loop for file in svk-status-info
        thereis (svk-status-line-info->has-usermark file)))

(defun svk-status-ui-information-hash-table ()
  (let ((st-info svk-status-info)
        (svk-status-ui-information (make-hash-table :test 'equal)))
    (while st-info
      (svk-puthash (svk-status-line-info->filename (car st-info))
                   (svk-status-line-info->ui-status (car st-info))
                   svk-status-ui-information)
      (setq st-info (cdr st-info)))
    svk-status-ui-information))


(defun svk-status-create-arg-file (file-name prefix file-info-list postfix)
  (with-temp-file file-name
    (insert prefix)
    (let ((st-info file-info-list))
      (while st-info
        (insert (svk-status-line-info->filename (car st-info)))
        (insert "\n")
        (setq st-info (cdr st-info)))

    (insert postfix))))

(defun svk-status-show-process-buffer-internal (&optional scroll-to-top)
  (when (string= (buffer-name) svk-status-buffer-name)
    (delete-other-windows))
  (pop-to-buffer "*svk-process*")
  (when svk-status-wash-control-M-in-process-buffers
    (svk-status-remove-control-M))
  (when scroll-to-top
    (goto-char (point-min)))
  (other-window 1))

(defun svk-status-show-process-output (cmd &optional scroll-to-top)
  "Display the result of a svk command.
Consider svk-status-window-alist to choose the buffer name."
  (let ((window-mode (cadr (assoc cmd svk-status-window-alist))))
    (cond ((eq window-mode nil) ;; use *svk-process* buffer
           (setq svk-status-last-output-buffer-name "*svk-process*"))
          ((eq window-mode t) ;; use *svk-info* buffer
           (setq svk-status-last-output-buffer-name "*svk-info*"))
          ((eq window-mode 'invisible) ;; don't display the buffer
           (setq svk-status-last-output-buffer-name nil))
          (t
           (setq svk-status-last-output-buffer-name window-mode)))
    (when svk-status-last-output-buffer-name
      (if window-mode
          (progn
            (unless svk-status-preserve-window-configuration
              (when (string= (buffer-name) svk-status-buffer-name)
                (delete-other-windows)))
            (pop-to-buffer "*svk-process*")
            (switch-to-buffer (get-buffer-create svk-status-last-output-buffer-name))
            (let ((buffer-read-only nil))
              (delete-region (point-min) (point-max))
              (insert-buffer-substring "*svk-process*")
              (when scroll-to-top
                (goto-char (point-min))))
            (other-window 1))
        (svk-status-show-process-buffer-internal scroll-to-top)))))


(defun svk-status-show-svk-log (arg)
  "Run `svk log' on current working copy.
The output is put into the *svk-log* buffer
The optional prefix argument ARG determines which switches are passed to `svk log':
 no prefix               --- use whatever is in the list `svk-status-default-log-arguments'
 prefix argument of -1   --- use no arguments
 prefix argument of 0:   --- use the -q switch (quiet)
 other prefix arguments: --- use the -v switch (verbose)

See `svk-status-marked-files' for what counts as selected."
  (interactive "P")
  (let ((switches (cond ((eq arg 0)  '("-q"))
                        ((eq arg -1) '())
                        (arg         '("-v"))
                        (t           svk-status-default-log-arguments))))
    (svk-run-svk t t 'log "log" switches)
    (save-excursion
      (set-buffer "*svk-process*")
      (svk-log-view-mode))))

(defun svk-status-info ()
  "Run `svk info' on all selected files.
See `svk-status-marked-files' for what counts as selected."
  (interactive)
  (let ((file-names (svk-status-marked-file-names)))
    (if file-names (svk-run-svk t t 'info "info" "--" file-names))))

;; Todo: add possiblity to specify the revision
(defun svk-status-blame ()
  "Run `svk blame' on the current file."
  (interactive)
  ;;(svk-run-svk t t 'blame "blame" "-r" "BASE" (svk-status-line-info->filename (svk-status-get-line-information))))
  (svk-run-svk t t 'blame "blame" (svk-status-line-info->filename (svk-status-get-line-information))))

(defun svk-status-show-svk-diff (arg)
  "Run `svk diff' on the current file.
If the current file is a directory, compare it recursively.
If there is a newer revision in the repository, the diff is done against HEAD,
otherwise compare the working copy with BASE.
If ARG then prompt for revision to diff against."
  (interactive "P")
  (svk-status-ensure-cursor-on-file)
  (svk-status-show-svk-diff-internal (list (svk-status-get-line-information)) t
                                     (if arg :ask :auto)))

(defun svk-status-show-svk-diff-for-marked-files (arg)
  "Run `svk diff' on all selected files.
If some files have been marked, compare those non-recursively;
this is because marking a directory with \\[svk-status-set-user-mark]
normally marks all of its files as well.
If no files have been marked, compare recursively the file at point.
If ARG then prompt for revision to diff against, else compare working copy with BASE."
  (interactive "P")
  (svk-status-show-svk-diff-internal (svk-status-marked-files)
                                     (not (svk-status-some-files-marked-p))
                                     (if arg :ask "BASE")))

(defun svk-status-show-svk-diff-internal (line-infos recursive revision)
  ;; REVISION must be one of:
  ;; - a string: whatever the -r option allows.
  ;; - `:ask': asks the user to specify the revision, which then becomes
  ;;   saved in `minibuffer-history' rather than in `command-history'.
  ;; - `:auto': use "HEAD" if an update is known to exist, "BASE" otherwise.
  ;; In the future, `nil' might mean omit the -r option entirely;
  ;; but that currently seems to imply "BASE", so we just use that.
  (when (eq revision :ask)
    (setq revision (svk-status-read-revision-string
                    "Diff with files for version: " "PREV")))

  (let ((clear-buf t)
        (beginning nil))
    (dolist (line-info line-infos)
      (svk-run-svk nil clear-buf 'diff "diff" svk-status-default-diff-arguments
                   "-r" (if (eq revision :auto)
                            (if (svk-status-line-info->update-available line-info)
                                "HEAD" "BASE")
                          revision)
                   (unless recursive "--non-recursive")
                   (svk-status-line-info->filename line-info))
      (setq clear-buf nil)

      ;; "svk diff --non-recursive" skips only subdirectories, not files.
      ;; But a non-recursive diff via psvk should skip files too, because
      ;; the user would have marked them if he wanted them to be compared.
      ;; So we'll look for the "Index: foo" line that marks the first file
      ;; in the diff output, and delete it and everything that follows.
      ;; This is made more complicated by the fact that `svk-status-activate-diff-mode'
      ;; expects the output to be left in the *svk-process* buffer.
      (unless recursive
        ;; Check `directory-p' relative to the `default-directory' of the
        ;; "*svk-status*" buffer, not that of the "*svk-process*" buffer.
        (let ((directory-p (svk-status-line-info->directory-p line-info)))
          (with-current-buffer "*svk-process*"
            (when directory-p
              (goto-char (or beginning (point-min)))
              (when (re-search-forward "^Index: " nil t)
                (delete-region (match-beginning 0) (point-max))))
            (goto-char (setq beginning (point-max))))))))
  (svk-status-activate-diff-mode))

(defun svk-status-diff-save-current-defun-as-kill ()
  "Copy the function name for the change at point to the kill-ring.
That function uses `add-log-current-defun'"
  (interactive)
  (let ((func-name (add-log-current-defun)))
    (if func-name
        (progn
          (kill-new func-name)
          (message "Copied %S" func-name))
      (message "No current defun detected."))))


(defun svk-status-activate-diff-mode ()
  "Show the *svk-process* buffer, using the diff-mode."
  (svk-status-show-process-output 'diff t)
  (save-excursion
    (set-buffer svk-status-last-output-buffer-name)
    (svk-status-diff-mode)
    (setq buffer-read-only t)))


(define-derived-mode svk-status-diff-mode fundamental-mode "svk-diff"
  "Major mode to display svk diffs. Derives from `diff-mode'.

Commands:
\\{svk-status-diff-mode-map}
"
  (let ((diff-mode-shared-map (copy-keymap svk-status-diff-mode-map))
        major-mode mode-name)
    (diff-mode)))

(defun svk-status-show-process-buffer ()
  "Show the content of the *svk-process* buffer"
  (interactive)
  (svk-status-show-process-output nil))

(defun svk-status-add-file-recursively (arg)
  "Run `svk add' on all selected files.
When a directory is added, add files recursively.
See `svk-status-marked-files' for what counts as selected.
When this function is called with a prefix argument, use the actual file instead."
  (interactive "P")
  (let ((file-names (svk-status-get-file-list-names (not arg))))
    (message "adding: %s"  (mapconcat 'identity file-names ", "))
    (svk-run-svk t t 'add (append (list "add") file-names))))

(defun svk-status-add-file (arg)
  "Run `svk add' on all selected files.
When a directory is added, don't add the files of the directory
 (svk add --non-recursive <file-list> is called).
See `svk-status-marked-files' for what counts as selected.
When this function is called with a prefix argument, use the actual file instead."
  (interactive "P")
  (let ((file-names (svk-status-get-file-list-names (not arg))))
    (message "adding: %s" (mapconcat 'identity file-names ", "))
    (svk-run-svk t t 'add (append (list "add" "--non-recursive") file-names))
    ))

(defun svk-status-make-directory (dir)
  "Run `svk mkdir DIR'."
  ;; TODO: Allow entering a URI interactively.
  ;; Currently, `read-file-name' corrupts it.
  (interactive (list (read-file-name "Make directory: "
                                     (svk-status-directory-containing-point t))))
  (unless (string-match "^[^:/]+://" dir) ; Is it a URI?
    (setq dir (file-relative-name dir)))
  (svk-run-svk t t 'mkdir "mkdir" "--" dir))

;;TODO: write a svk-status-cp similar to this---maybe a common
;;function to do both?
(defun svk-status-mv ()
  "Prompt for a destination, and `svk mv' selected files there.
See `svk-status-marked-files' for what counts as `selected'.

If one file was selected then the destination DEST should be a
filename to rename the selected file to, or a directory to move the
file into; if multiple files were selected then DEST should be a
directory to move the selected files into.

The default DEST is the directory containing point.

BUG: If we've marked some directory containging a file as well as the
file itself, then we should just mv the directory, but this implementation
doesn't check for that.
SOLUTION: for each dir, umark all its contents (but not the dir
itself) before running mv."
  (interactive)
  (let* ((marked-files (svk-status-marked-files))
         (num-of-files (length marked-files))
         dest)
    (if (= 1 num-of-files)
        ;; one file to rename, prompt for new name, or directory to move the
        ;; file into.
        (setq dest (read-file-name (format "Rename %s to: "
                                           (svk-status-line-info->filename (car marked-files)))
                                   (svk-status-directory-containing-point t)))
      ;;multiple files selected, so prompt for existing directory to mv them into.
      (setq dest (svk-read-directory-name (format "Move %d files to directory: " num-of-files)
                                          (svk-status-directory-containing-point t) nil t))
      (unless (file-directory-p dest)
        (error "%s is not a directory" dest)))
    (when (string= dest "")
      (error "No destination entered; no files moved"))
    (unless (string-match "^[^:/]+://" dest) ; Is it a URI?
      (setq dest (file-relative-name dest)))
;
    ;;do the move: svk mv only lets us move things once at a time, so
    ;;we need to run svk mv once for each file (hence second arg to
    ;;svk-run-svk is nil.)

    ;;TODO: before doing any moving, For every marked directory,
    ;;ensure none of its contents are also marked, since we dont want
    ;;to move both file *and* its parent...
    ;; what about hidden files?? what if user marks a dir+contents, then presses `_' ??
;;   ;one solution:
;;      (dolist (original marked-files)
;;          (when (svk-status-line-info->directory-p original)
;;              ;; run  svk-status-goto-file-name to move point to line of file
;;              ;; run  svk-status-unset-user-mark to unmark dir+all contents
;;              ;; run  svk-status-set-user-mark   to remark dir
;;              ;; maybe check for local mods here, and unmark if user does't say --force?
;;              ))
    (dolist (original marked-files)
      (let ((original-name (svk-status-line-info->filename original))
            (original-filemarks (svk-status-line-info->filemark original))
            (original-propmarks (svk-status-line-info->propmark original)))
        (cond
         ((or (eq original-filemarks 77)  ;;original has local mods: maybe do `svk mv --force'
              (eq original-propmarks 77)) ;;original has local prop mods: maybe do `svk mv --force'
          (if (yes-or-no-p (format "%s has local modifications; use `--force' to really move it? "
                                   original-name))
              (svk-run-svk nil t 'mv "mv" "--force" "--" original-name dest)
            (message "Not moving %s" original-name)))
         ((eq original-filemarks 63) ;;original is unversioned: maybe do plain `mv'
          (if (yes-or-no-p (format "%s is unversioned.  Use plain `mv -i %s %s'? "
                                   original-name original-name dest))
              (call-process "mv" nil (get-buffer-create "*svk-process*") nil "-i" original-name dest)
            (message "Not moving %s" original-name)))

         ((eq original-filemarks 65) ;;original has `A' mark (eg it was `svk add'ed, but not committed)
          (message "Not moving %s (try committing it first)" original-name))

         ((eq original-filemarks 32) ;;original is unmodified: can use `svk mv'
          (svk-run-svk nil t 'mv "mv" "--" original-name dest))

         ;;file is conflicted in some way?
         (t
          (if (yes-or-no-p (format "The status of %s looks scary.  Risk moving it anyway? " original-name))
              (svk-run-svk nil t 'mv "mv" "--" original-name dest)
            (message "Not moving %s" original-name))))))
        (svk-status-update)))

(defun svk-status-revert ()
  "Run `svk revert' on all selected files.
See `svk-status-marked-files' for what counts as selected."
  (interactive)
  (let* ((file-names (svk-status-marked-file-names))
         (num-of-files (length file-names)))
    (when (yes-or-no-p
           (if (= 1 num-of-files)
               (format "Revert %s? " (car file-names))
             (format "Revert %d files? " num-of-files)))
      (message "reverting: %s" (mapconcat 'identity file-names ", "))
      (svk-run-svk t t 'revert (append (list "revert") file-names)))))

(defun svk-status-rm ()
  "Run `svk rm' on all selected files.
See `svk-status-marked-files' for what counts as selected."
  (interactive)
  (let* ((file-names (svk-status-marked-file-names))
         (num-of-files (length file-names)))
    (when (yes-or-no-p
           (if (= 1 num-of-files)
               (format "Remove %s? " (car file-names))
             (format "Remove %d files? " num-of-files)))
      (message "removing: %s" (mapconcat 'identity file-names ", "))
      (svk-run-svk t t 'rm (append (list "rm") file-names)))))

(defun svk-status-update-cmd ()
  "Run `svk update'."
  (interactive)
  (message "Running `svk update' for %s" default-directory)
  ;TODO: use file names also
  (svk-run-svk t t 'update "update"))

(defun svk-status-commit ()
  "Commit selected files.
If some files have been marked, commit those non-recursively;
this is because marking a directory with \\[svk-status-set-user-mark]
normally marks all of its files as well.
If no files have been marked, commit recursively the file at point."
  (interactive)
  (let* ((selected-files (svk-status-marked-files))
         (marked-files-p (svk-status-some-files-marked-p)))
    (setq svk-status-files-to-commit selected-files
          svk-status-recursive-commit (not marked-files-p))
    (svk-log-edit-show-files-to-commit)
    (svk-status-pop-to-commit-buffer)
    (when svk-log-edit-insert-files-to-commit
      (svk-log-edit-insert-files-to-commit))))

(defun svk-status-pop-to-commit-buffer ()
  (interactive)
  (setq svk-status-pre-commit-window-configuration (current-window-configuration))
  (let* ((use-existing-buffer (get-buffer "*svk-log-edit*"))
         (commit-buffer (get-buffer-create "*svk-log-edit*"))
         (dir default-directory))
    (pop-to-buffer commit-buffer)
    (setq default-directory dir)
    (unless use-existing-buffer
      (when (and svk-log-edit-file-name (file-readable-p svk-log-edit-file-name))
        (insert-file-contents svk-log-edit-file-name)))
    (svk-log-edit-mode)))

(defun svk-status-export ()
  "Run `svk export' for the current working copy.
Ask the user for the destination path.
`svk-status-default-export-directory' is suggested as export directory."
  (interactive)
  (let* ((src default-directory)
         (dir1-name (nth 1 (nreverse (split-string src "/"))))
         (dest (read-file-name (format "Export %s to " src) (concat svk-status-default-export-directory dir1-name))))
    (svk-run-svk t t 'export "export" (expand-file-name src) (expand-file-name dest))
    (message "svk-status-export %s %s" src dest)))

(defun svk-status-cleanup (arg)
  "Run `svk cleanup' on all selected files.
See `svk-status-marked-files' for what counts as selected.
When this function is called with a prefix argument, use the actual file instead."
  (interactive "P")
  (let ((file-names (svk-status-get-file-list-names (not arg))))
    (if file-names
        (progn
          (message "svk-status-cleanup %S" file-names)
          (svk-run-svk t t 'cleanup (append (list "cleanup") file-names)))
      (message "No valid file selected - No status cleanup possible"))))

(defun svk-status-resolved ()
  "Run `svk resolved' on all selected files.
See `svk-status-marked-files' for what counts as selected."
  (interactive)
  (let* ((marked-files (svk-status-marked-files))
         (num-of-files (length marked-files)))
    (when (yes-or-no-p
           (if (= 1 num-of-files)
               (format "Resolve %s? " (svk-status-line-info->filename (car marked-files)))
             (format "Resolve %d files? " num-of-files)))
      (message "resolving: %S" (svk-status-marked-file-names))
      (svk-status-create-arg-file svk-status-temp-arg-file "" (svk-status-marked-files) "")
      (svk-run-svk t t 'resolved "resolved" "--targets" svk-status-temp-arg-file))))


; (defun svn-status-svnversion ()
;   "Run svnversion on the directory that contains the file at point."
;   (interactive)
;   (svn-status-ensure-cursor-on-file)
;   (let ((simple-path (svn-status-line-info->filename (svn-status-get-line-information)))
;         (full-path (svn-status-line-info->full-path (svn-status-get-line-information)))
;         (version))
;     (unless (file-directory-p simple-path)
;       (setq simple-path (or (file-name-directory simple-path) "."))
;       (setq full-path (file-name-directory full-path)))
;     (setq version (shell-command-to-string (concat "svnversion -n " full-path)))
;     (message "svnversion for '%s': %s" simple-path version)
;     version))

;; --------------------------------------------------------------------------------
;; Update the `svk-status-buffer-name' buffer, when a file is saved
;; --------------------------------------------------------------------------------

(defvar svk-status-file-modified-after-save-flag ?m
  "Flag shown whenever a file is modified and saved in Emacs.
The flag is shown in the `svk-status-buffer-name' buffer.
Recommended values are ?m or ?M.")
(defun svk-status-after-save-hook ()
  "Set a modified indication, when a file is saved from a svk working copy."
  (let* ((svk-dir (car-safe svk-status-directory-history))
         (svk-dir (when svk-dir (expand-file-name svk-dir)))
         (file-dir (file-name-directory (buffer-file-name)))
         (svk-dir-len (length (or svk-dir "")))
         (file-dir-len (length file-dir))
         (file-name))
    (when (and (get-buffer svk-status-buffer-name)
               svk-dir
               (>= file-dir-len svk-dir-len)
               (string= (substring file-dir 0 svk-dir-len) svk-dir))
      (setq file-name (substring (buffer-file-name) svk-dir-len))
      ;;(message "In svk-status directory %S" file-name)
      (let ((st-info svk-status-info)
            (i-fname))
        (while st-info
          (setq i-fname (svk-status-line-info->filename (car st-info)))
          ;;(message "i-fname=%S" i-fname)
          (when (and (string= file-name i-fname)
                     (not (eq (svk-status-line-info->filemark (car st-info)) ??)))
            (svk-status-line-info->set-filemark (car st-info)
                                                svk-status-file-modified-after-save-flag)
            (save-window-excursion
              (set-buffer svk-status-buffer-name)
              (save-excursion
                (let ((buffer-read-only nil)
                      (pos (svk-status-get-file-name-buffer-position i-fname)))
                  (if pos
                      (progn
                        (goto-char pos)
                        (delete-region (svk-point-at-bol) (svk-point-at-eol))
                        (svk-insert-line-in-status-buffer (car st-info))
                        (delete-char 1))
                    (message "psvk: file %s not found, updating %s buffer content..."
                             i-fname svk-status-buffer-name)
                    (svk-status-update-buffer))))))
          (setq st-info (cdr st-info))))))
  nil)

(add-hook 'after-save-hook 'svk-status-after-save-hook)

;; --------------------------------------------------------------------------------
;; Getting older revisions
;; --------------------------------------------------------------------------------

(defun svk-status-get-specific-revision (arg)
  "Retrieve older revisions.
The older revisions are stored in backup files named F.~REVISION~.

When the function is called without a prefix argument: get all marked files.
With a prefix argument: get only the actual file."
  (interactive "P")
  (svk-status-get-specific-revision-internal
   (svk-status-get-file-list (not arg))
   :ask))

(defun svk-status-get-specific-revision-internal (line-infos revision)
  "Retrieve older revisions of files.
LINE-INFOS is a list of line-info structures (see
`svk-status-get-line-information').
REVISION is one of:
- a string: whatever the -r option allows.
- `:ask': asks the user to specify the revision, which then becomes
  saved in `minibuffer-history' rather than in `command-history'.
- `:auto': Use \"HEAD\" if an update is known to exist, \"BASE\" otherwise.

After the call, `svk-status-get-revision-file-info' will be an alist
\((WORKING-FILE-NAME . RETRIEVED-REVISION-FILE-NAME) ...).  These file
names are relative to the directory where `svk-status' was run."
  ;; In `svk-status-show-svk-diff-internal', there is a comment
  ;; that REVISION `nil' might mean omitting the -r option entirely.
  ;; That doesn't seem like a good idea with svk cat.
  ;;
  ;; TODO: Return the alist, instead of storing it in a variable.

  (when (eq revision :ask)
    (setq revision (svk-status-read-revision-string
                    "Get files for version: " "PREV")))

  (let ((count (length line-infos)))
    (if (= count 1)
        (let ((line-info (car line-infos)))
          (message "Getting revision %s of %s"
                   (if (eq revision :auto)
                       (if (svk-status-line-info->update-available line-info)
                           "HEAD" "BASE")
                     revision)
                   (svk-status-line-info->filename line-info)))
      ;; We could compute "Getting HEAD of 8 files and BASE of 11 files"
      ;; but that'd be more bloat than it's worth.
      (message "Getting revision %s of %d files"
               (if (eq revision :auto) "HEAD or BASE" revision)
               count)))

  (setq svk-status-get-specific-revision-file-info '())
  (dolist (line-info line-infos)
    (let* ((revision (if (eq revision :auto)
                         (if (svk-status-line-info->update-available line-info)
                             "HEAD" "BASE")
                       revision))       ;must be a string by this point
           (file-name (svk-status-line-info->filename line-info))
           ;; If REVISION is e.g. "HEAD", should we find out the actual
           ;; revision number and save "foo.~123~" rather than "foo.~HEAD~"?
           ;; OTOH, `auto-mode-alist' already ignores ".~HEAD~" suffixes,
           ;; and if users often want to know the revision numbers of such
           ;; files, they can use svn:keywords.
           (file-name-with-revision (concat file-name ".~" revision "~")))
      ;; `add-to-list' would unnecessarily check for duplicates.
      (push (cons file-name file-name-with-revision)
            svk-status-get-specific-revision-file-info)
      (save-excursion
        (let ((content
               (with-temp-buffer
                 (if (string= revision "BASE")
                     (insert-file-contents (concat (file-name-directory file-name)
                                                   (svk-wc-adm-dir-name)
                                                   "/text-base/"
                                                   (file-name-nondirectory file-name)
                                                   ".svk-base"))
                   (progn
                     (svk-run-svk nil t 'cat "cat" "-r" revision file-name)
                     ;;todo: error processing
                     ;;svk: Filesystem has no item
                     ;;svk: file not found: revision `15', path `/trunk/file.txt'
                     (insert-buffer-substring "*svk-process*")))
                 (buffer-string))))
          (find-file file-name-with-revision)
          (setq buffer-read-only nil)
          (erase-buffer)  ;Widen, because we'll save the whole buffer.
          (insert content)
          (save-buffer)))))
  (setq svk-status-get-specific-revision-file-info
        (nreverse svk-status-get-specific-revision-file-info))
  (message "svk-status-get-specific-revision-file-info: %S"
           svk-status-get-specific-revision-file-info))


(defun svk-status-ediff-with-revision (arg)
  "Run ediff on the current file with a previous revision.
If ARG then prompt for revision to diff against."
  (interactive "P")
  (svk-status-get-specific-revision-internal
   (list (svk-status-get-line-information))
   (if arg :ask :auto))
  (let* ((ediff-after-quit-destination-buffer (current-buffer))
         (my-buffer (find-file-noselect (caar svk-status-get-specific-revision-file-info)))
         (base-buff (find-file-noselect (cdar svk-status-get-specific-revision-file-info)))
         (svk-transient-buffers (list base-buff ))
         (startup-hook '(svk-ediff-startup-hook)))
    (ediff-buffers base-buff my-buffer startup-hook)))

(defun svk-ediff-startup-hook ()
  (add-hook 'ediff-after-quit-hook-internal
        `(lambda ()
           (svk-ediff-exit-hook
        ',ediff-after-quit-destination-buffer ',svk-transient-buffers))
        nil 'local))

(defun svk-ediff-exit-hook (svk-buf tmp-bufs)
  ;; kill the temp buffers (and their associated windows)
  (dolist (tb tmp-bufs)
    (when (and tb (buffer-live-p tb) (not (buffer-modified-p tb)))
      (let ((win (get-buffer-window tb t)))
    (when win (delete-window win))
    (kill-buffer tb))))
  ;; switch back to the *svk* buffer
  (when (and svk-buf (buffer-live-p svk-buf)
         (not (get-buffer-window svk-buf t)))
    (ignore-errors (switch-to-buffer svk-buf))))


(defun svk-status-read-revision-string (prompt &optional default-value)
  "Prompt the user for a svk revision number."
  (interactive)
  (read-string prompt default-value))

;; --------------------------------------------------------------------------------
;; SVK process handling
;; --------------------------------------------------------------------------------

(defun svk-process-kill ()
  "Kill the current running svk process."
  (interactive)
  (let ((process (get-process "svk")))
    (if process
        (delete-process process)
      (message "No running svk process"))))

(defun svk-process-send-string (string &optional send-passwd)
  "Send a string to the running svk process.
This is useful, if the running svk process asks the user a question.
Note: use C-q C-j to send a line termination character."
  (interactive "sSend string to svk process: ")
  (save-excursion
    (set-buffer "*svk-process*")
    (goto-char (point-max))
    (let ((buffer-read-only nil))
      (insert (if send-passwd (make-string (length string) ?.) string)))
    (set-marker (process-mark (get-process "svk")) (point)))
  (process-send-string "svk" string))

;; --------------------------------------------------------------------------------
;; Property List stuff
;; --------------------------------------------------------------------------------

(defun svk-status-property-list ()
  (interactive)
  (let ((file-names (svk-status-marked-file-names)))
    (if file-names
        (progn
          (svk-run-svk t t 'proplist (append (list "proplist" "-v") file-names)))
      (message "No valid file selected - No property listing possible"))))

(defun svk-status-proplist-start ()
  (svk-status-ensure-cursor-on-file)
  (svk-run-svk t t 'proplist-parse "proplist" (svk-status-line-info->filename
                                               (svk-status-get-line-information))))
(defun svk-status-property-edit-one-entry (arg)
  "Edit a property.
When called with a prefix argument, it is possible to enter a new property."
  (interactive "P")
  (setq svk-status-property-edit-must-match-flag (not arg))
  (svk-status-proplist-start))

(defun svk-status-property-set ()
  (interactive)
  (setq svk-status-property-edit-must-match-flag nil)
  (svk-status-proplist-start))

(defun svk-status-property-delete ()
  (interactive)
  (setq svk-status-property-edit-must-match-flag t)
  (svk-status-proplist-start))

(defun svk-status-property-parse-property-names ()
  ;(svk-status-show-process-buffer-internal t)
  (message "svk-status-property-parse-property-names")
  (let ((pl)
        (prop-name)
        (prop-value))
    (save-excursion
      (set-buffer "*svk-process*")
      (goto-char (point-min))
      (forward-line 1)
      (while (looking-at "  \\(.+\\)")
        (setq pl (append pl (list (match-string 1))))
        (forward-line 1)))
    ;(cond last-command: svk-status-property-set, svk-status-property-edit-one-entry
    (cond ((eq last-command 'svk-status-property-edit-one-entry)
           ;;(message "svk-status-property-edit-one-entry")
           (setq prop-name
                 (completing-read "Set Property - Name: " (mapcar 'list pl)
                                  nil svk-status-property-edit-must-match-flag))
           (unless (string= prop-name "")
             (save-excursion
               (set-buffer svk-status-buffer-name)
               (svk-status-property-edit (list (svk-status-get-line-information))
                                         prop-name))))
          ((eq last-command 'svk-status-property-set)
           (message "svk-status-property-set")
           (setq prop-name
                 (completing-read "Set Property - Name: " (mapcar 'list pl) nil nil))
           (setq prop-value (read-from-minibuffer "Property value: "))
           (unless (string= prop-name "")
             (save-excursion
               (set-buffer svk-status-buffer-name)
               (message "Setting property %s := %s for %S" prop-name prop-value
                        (svk-status-marked-file-names))
               (let ((file-names (svk-status-marked-file-names)))
                 (when file-names
                   (svk-run-svk nil t 'propset
                                (append (list "propset" prop-name (shell-quote-argument prop-value) "--") file-names))
                   )
                 )
               (message "propset finished.")
               )))
          ((eq last-command 'svk-status-property-delete)
           (setq prop-name
                 (completing-read "Delete Property - Name: " (mapcar 'list pl) nil t))
           (unless (string= prop-name "")
             (save-excursion
               (set-buffer svk-status-buffer-name)
               (let ((file-names (svk-status-marked-file-names)))
                 (when file-names
                   (message "Going to delete prop %s for %s" prop-name file-names)
                   (svk-run-svk t t 'propdel
                                (append (list "propdel" prop-name) file-names))))))))))

(defun svk-status-property-edit (file-info-list prop-name &optional new-prop-value)
  (let* ((commit-buffer (get-buffer-create "*svk-property-edit*"))
         (dir default-directory)
         ;; now only one file is implemented ...
         (file-name (svk-status-line-info->filename (car file-info-list)))
         (prop-value))
    (message "Edit property %s for file %s" prop-name file-name)
    (svk-run-svk nil t 'propget-parse "propget" prop-name file-name)
    (save-excursion
      (set-buffer "*svk-process*")
      (setq prop-value (if (> (point-max) 1)
                           (buffer-substring (point-min) (- (point-max) 1))
                         "")))
    (setq svk-status-propedit-property-name prop-name)
    (setq svk-status-propedit-file-list file-info-list)
    (setq svk-status-pre-propedit-window-configuration (current-window-configuration))
    (pop-to-buffer commit-buffer)
    ;; If the buffer has been narrowed, `svk-prop-edit-done' will use
    ;; only the accessible part.  So we need not erase the rest here.
    (delete-region (point-min) (point-max))
    (setq default-directory dir)
    (insert prop-value)
    (svk-status-remove-control-M)
    (when new-prop-value
      (when (listp new-prop-value)
        (message "Adding new prop values %S " new-prop-value)
        (while new-prop-value
          (goto-char (point-min))
          (unless (re-search-forward
                   (concat "^" (regexp-quote (car new-prop-value)) "$") nil t)
            (goto-char (point-max))
            (when (> (current-column) 0) (insert "\n"))
            (insert (car new-prop-value)))
          (setq new-prop-value (cdr new-prop-value)))))
    (svk-prop-edit-mode)))

(defun svk-status-property-set-property (file-info-list prop-name prop-value)
  "Set a property on a given file list."
  (save-excursion
    (set-buffer (get-buffer-create "*svk-property-edit*"))
    ;; If the buffer has been narrowed, `svk-prop-edit-do-it' will use
    ;; only the accessible part.  So we need not erase the rest here.
    (delete-region (point-min) (point-max))
    (insert prop-value))
  (setq svk-status-propedit-file-list file-info-list)
  (setq svk-status-propedit-property-name prop-name)
  (svk-prop-edit-do-it nil)
  (svk-status-update))


(defun svk-status-get-directory (line-info)
  (let* ((file-name (svk-status-line-info->filename line-info))
         (file-dir (file-name-directory file-name)))
    ;;(message "file-dir: %S" file-dir)
    (if file-dir
        (substring file-dir 0 (- (length file-dir) 1))
      ".")))

(defun svk-status-get-file-list-per-directory (files)
  ;;(message "%S" files)
  (let ((dir-list nil)
        (i files)
        (j)
        (dir))
    (while i
      (setq dir (svk-status-get-directory (car i)))
      (setq j (assoc dir dir-list))
      (if j
          (progn
            ;;(message "dir already present %S %s" j dir)
            (setcdr j (append (cdr j) (list (car i)))))
        (setq dir-list (append dir-list (list (list dir (car i))))))
      (setq i (cdr i)))
    ;;(message "svk-status-get-file-list-per-directory: %S" dir-list)
    dir-list))

(defun svk-status-property-ignore-file ()
  (interactive)
  (let ((d-list (svk-status-get-file-list-per-directory (svk-status-marked-files)))
        (dir)
        (f-info)
        (ext-list))
    (while d-list
      (setq dir (caar d-list))
      (setq f-info (cdar d-list))
      (setq ext-list (mapcar '(lambda (i)
                                (svk-status-line-info->filename-nondirectory i)) f-info))
      ;;(message "ignore in dir %s: %S" dir f-info)
      (save-window-excursion
        (when (y-or-n-p (format "Ignore %S for %s? " ext-list dir))
          (svk-status-property-edit
           (list (svk-status-find-info-for-file-name dir)) "svn:ignore" ext-list)
          (svk-prop-edit-do-it nil)))   ; synchronous
      (setq d-list (cdr d-list)))
    (svk-status-update)))

(defun svk-status-property-ignore-file-extension ()
  (interactive)
  (let ((d-list (svk-status-get-file-list-per-directory (svk-status-marked-files)))
        (dir)
        (f-info)
        (ext-list))
    (while d-list
      (setq dir (caar d-list))
      (setq f-info (cdar d-list))
      ;;(message "ignore in dir %s: %S" dir f-info)
      (setq ext-list nil)
      (while f-info
        (add-to-list 'ext-list (concat "*."
                                       (file-name-extension
                                        (svk-status-line-info->filename (car f-info)))))
        (setq f-info (cdr f-info)))
      ;;(message "%S" ext-list)
      (save-window-excursion
        (when (y-or-n-p (format "Ignore %S for %s? " ext-list dir))
          (svk-status-property-edit
           (list (svk-status-find-info-for-file-name dir)) "svn:ignore"
           ext-list)
          (svk-prop-edit-do-it nil)))
      (setq d-list (cdr d-list)))
    (svk-status-update)))

(defun svk-status-property-edit-svn-ignore ()
  (interactive)
  (let* ((line-info (svk-status-get-line-information))
         (dir (if (svk-status-line-info->directory-p line-info)
                  (svk-status-line-info->filename line-info)
                (svk-status-get-directory line-info))))
    (svk-status-property-edit
     (list (svk-status-find-info-for-file-name dir)) "svn:ignore")
    (message "Edit svn:ignore on %s" dir)))


(defun svk-status-property-set-keyword-list ()
  "Edit the svn:keywords property on the marked files."
  (interactive)
  ;;(message "Set svn:keywords for %S" (svk-status-marked-file-names))
  (svk-status-property-edit (svk-status-marked-files) "svn:keywords"))

(defun svk-status-property-set-eol-style ()
  "Edit the svn:eol-style property on the marked files."
  (interactive)
  (svk-status-property-set-property
   (svk-status-marked-files) "svn:eol-style"
   (completing-read "Set svn:eol-style for the marked files: "
                    (mapcar 'list '("native" "CRLF" "LF" "CR"))
                    nil t)))

(defun svk-status-property-set-executable ()
  "Set the svn:executable property on the marked files."
  (interactive)
  (svk-status-property-set-property (svk-status-marked-files) "svn:executable" "*"))

;; --------------------------------------------------------------------------------
;; svk-prop-edit-mode:
;; --------------------------------------------------------------------------------

(defvar svk-prop-edit-mode-map () "Keymap used in `svk-prop-edit-mode' buffers.")
(put 'svk-prop-edit-mode-map 'risky-local-variable t) ;for Emacs 20.7

(when (not svk-prop-edit-mode-map)
  (setq svk-prop-edit-mode-map (make-sparse-keymap))
  (define-key svk-prop-edit-mode-map [(control ?c) (control ?c)] 'svk-prop-edit-done)
  (define-key svk-prop-edit-mode-map [(control ?c) (control ?d)] 'svk-prop-edit-svk-diff)
  (define-key svk-prop-edit-mode-map [(control ?c) (control ?s)] 'svk-prop-edit-svk-status)
  (define-key svk-prop-edit-mode-map [(control ?c) (control ?l)] 'svk-prop-edit-svk-log)
  (define-key svk-prop-edit-mode-map [(control ?c) (control ?q)] 'svk-prop-edit-abort))

(easy-menu-define svk-prop-edit-mode-menu svk-prop-edit-mode-map
"'svk-prop-edit-mode' menu"
                  '("SVK-PropEdit"
                    ["Commit" svk-prop-edit-done t]
                    ["Show Diff" svk-prop-edit-svk-diff t]
                    ["Show Status" svk-prop-edit-svk-status t]
                    ["Show Log" svk-prop-edit-svk-log t]
                    ["Abort" svk-prop-edit-abort t]))

(defun svk-prop-edit-mode ()
  "Major Mode to edit file properties of files under svk control.
Commands:
\\{svk-prop-edit-mode-map}"
  (interactive)
  (kill-all-local-variables)
  (use-local-map svk-prop-edit-mode-map)
  (easy-menu-add svk-prop-edit-mode-menu)
  (setq major-mode 'svk-prop-edit-mode)
  (setq mode-name "svk-prop-edit"))

(defun svk-prop-edit-abort ()
  (interactive)
  (bury-buffer)
  (set-window-configuration svk-status-pre-propedit-window-configuration))

(defun svk-prop-edit-done ()
  (interactive)
  (svk-prop-edit-do-it t))

(defun svk-prop-edit-do-it (async)
  (let ((file-names (mapcar 'svk-status-line-info->filename svk-status-propedit-file-list)))
    (message "svk propset %s on %s"
             svk-status-propedit-property-name
             (mapconcat 'identity file-names ", "))
    (save-excursion
      (set-buffer (get-buffer "*svk-property-edit*"))
      (when (fboundp 'set-buffer-file-coding-system)
        (set-buffer-file-coding-system 'undecided-unix nil))
      (setq svk-status-propedit-property-value (buffer-string)))
    (when file-names            ; there are files to change properties
      (setq svk-status-propedit-file-list nil)
      (svk-run-svk async t 'propset
                   (append
                    (list "propset"
                          svk-status-propedit-property-name
                          svk-status-propedit-property-value
                          "--")
                    file-names))
      (unless async (setq svk-status-propedit-property-value nil)))
    (when svk-status-pre-propedit-window-configuration
      (set-window-configuration svk-status-pre-propedit-window-configuration))))

(defun svk-prop-edit-svk-diff (arg)
  (interactive "P")
  (set-buffer svk-status-buffer-name)
  ;; Because propedit is not recursive in our use, neither is this diff.
  (svk-status-show-svk-diff-internal svk-status-propedit-file-list nil
                                     (if arg :ask "BASE")))

(defun svk-prop-edit-svk-log (arg)
  (interactive "P")
  (set-buffer svk-status-buffer-name)
  (svk-status-show-svk-log arg))

(defun svk-prop-edit-svk-status ()
  (interactive)
  (pop-to-buffer svk-status-buffer-name)
  (other-window 1))

;; --------------------------------------------------------------------------------
;; svk-log-edit-mode:
;; --------------------------------------------------------------------------------

(defvar svk-log-edit-mode-map () "Keymap used in `svk-log-edit-mode' buffers.")
(put 'svk-log-edit-mode-map 'risky-local-variable t) ;for Emacs 20.7

(defvar svk-log-edit-mode-menu) ;really defined with `easy-menu-define' below.

(if svk-log-edit-use-log-edit-mode
    (define-derived-mode svk-log-edit-mode log-edit-mode "svk-log-edit"
      "Wrapper around `log-edit-mode' for psvk.el"
      (easy-menu-add svk-log-edit-mode-menu)
      (run-hooks 'svk-log-edit-mode-hook)
      (setq svk-log-edit-update-log-entry nil)
      (set (make-local-variable 'log-edit-callback) 'svk-log-edit-done)
      (set (make-local-variable 'log-edit-listfun) 'svk-log-edit-files-to-commit)
      (set (make-local-variable 'log-edit-initial-files) (log-edit-files))
      (message "Press %s when you are done editing."
               (substitute-command-keys "\\[log-edit-done]"))
      )
  (defun svk-log-edit-mode ()
    "Major Mode to edit svk log messages.
Commands:
\\{svk-log-edit-mode-map}"
    (interactive)
    (kill-all-local-variables)
    (use-local-map svk-log-edit-mode-map)
    (easy-menu-add svk-log-edit-mode-menu)
    (setq major-mode 'svk-log-edit-mode)
    (setq mode-name "svk-log-edit")
    (setq svk-log-edit-update-log-entry nil)
    (run-hooks 'svk-log-edit-mode-hook)))

(when (not svk-log-edit-mode-map)
  (setq svk-log-edit-mode-map (make-sparse-keymap))
  (unless svk-log-edit-use-log-edit-mode
    (define-key svk-log-edit-mode-map (kbd "C-c C-c") 'svk-log-edit-done))
  (define-key svk-log-edit-mode-map (kbd "C-c C-d") 'svk-log-edit-svk-diff)
  (define-key svk-log-edit-mode-map (kbd "C-c C-s") 'svk-log-edit-save-message)
  (define-key svk-log-edit-mode-map (kbd "C-c C-i") 'svk-log-edit-svk-status)
  (define-key svk-log-edit-mode-map (kbd "C-c C-l") 'svk-log-edit-svk-log)
  (define-key svk-log-edit-mode-map (kbd "C-c C-?") 'svk-log-edit-show-files-to-commit)
  (define-key svk-log-edit-mode-map (kbd "C-c C-z") 'svk-log-edit-erase-edit-buffer)
  (define-key svk-log-edit-mode-map (kbd "C-c C-q") 'svk-log-edit-abort))

(easy-menu-define svk-log-edit-mode-menu svk-log-edit-mode-map
"'svk-log-edit-mode' menu"
                  '("SVK-Log"
                    ["Save to disk" svk-log-edit-save-message t]
                    ["Commit" svk-log-edit-done t]
                    ["Show Diff" svk-log-edit-svk-diff t]
                    ["Show Status" svk-log-edit-svk-status t]
                    ["Show Log" svk-log-edit-svk-log t]
                    ["Show files to commit" svk-log-edit-show-files-to-commit t]
                    ["Erase buffer" svk-log-edit-erase-edit-buffer]
                    ["Abort" svk-log-edit-abort t]))
(put 'svk-log-edit-mode-menu 'risky-local-variable t)

(defun svk-log-edit-abort ()
  (interactive)
  (bury-buffer)
  (set-window-configuration svk-status-pre-commit-window-configuration))

(defun svk-log-edit-done ()
  (interactive)
  (save-excursion
    (set-buffer (get-buffer "*svk-log-edit*"))
    (when svk-log-edit-insert-files-to-commit
      (svk-log-edit-remove-comment-lines))
    (when (fboundp 'set-buffer-file-coding-system)
      (set-buffer-file-coding-system 'undecided-unix nil))
    (when (or svk-log-edit-update-log-entry svk-status-files-to-commit)
      (setq svk-status-temp-file-to-remove
            (concat svk-status-temp-dir "svk-log-edit.txt" svk-temp-suffix))
      (write-region (point-min) (point-max) svk-status-temp-file-to-remove nil 1)))
  (if svk-log-edit-update-log-entry
      (when (y-or-n-p "Update the log entry? ")
        ;;   svk propset svn:log --revprop -r11672 -F file
        (svk-run-svk nil t 'propset "propset" "svn:log" "--revprop"
                     (concat "-r" svk-log-edit-update-log-entry)
                     "-F" svk-status-temp-file-to-remove)
        (save-excursion
          (set-buffer "*svk-process*")
          (message "%s" (buffer-substring (point-min) (- (point-max) 1)))))
    (when svk-status-files-to-commit ; there are files to commit
      (setq svk-status-operated-on-dot
            (and (= 1 (length svk-status-files-to-commit))
                 (string= "." (svk-status-line-info->filename (car svk-status-files-to-commit)))))
      (svk-run-svk t t 'commit 
                   (append
                    (list
                     "commit"
                     (unless svk-status-recursive-commit "--non-recursive")
                     "-F" svk-status-temp-file-to-remove
                     svk-status-default-commit-arguments
                     )
                    (mapcar 'svk-status-line-info->filename svk-status-files-to-commit))))
    (set-window-configuration svk-status-pre-commit-window-configuration)
    (message "svk-log editing done")))

(defun svk-log-edit-svk-diff (arg)
  "Show the diff we are about to commit.
If ARG then show diff between some other version of the selected files."
  (interactive "P")
  (set-buffer svk-status-buffer-name)   ; TODO: is this necessary?
  ;; This call is very much like `svk-status-show-svk-diff-for-marked-files'
  ;; but uses commit-specific variables instead of the current marks.
  (svk-status-show-svk-diff-internal svk-status-files-to-commit
                                     svk-status-recursive-commit
                                     (if arg :ask "BASE")))

(defun svk-log-edit-svk-log (arg)
  (interactive "P")
  (set-buffer svk-status-buffer-name)
  (svk-status-show-svk-log arg))

(defun svk-log-edit-svk-status ()
  (interactive)
  (pop-to-buffer svk-status-buffer-name)
  (other-window 1))

(defun svk-log-edit-files-to-commit ()
  (mapcar 'svk-status-line-info->filename svk-status-files-to-commit))

(defun svk-log-edit-show-files-to-commit ()
  (interactive)
  (message "Files to commit%s: %S"
           (if svk-status-recursive-commit " recursively" "")
           (svk-log-edit-files-to-commit)))

(defun svk-log-edit-save-message ()
  "Save the current log message to the file `svk-log-edit-file-name'."
  (interactive)
  (write-region (point-min) (point-max) svk-log-edit-file-name))

(defun svk-log-edit-erase-edit-buffer ()
  "Delete everything in the *svk-log-edit* buffer."
  (interactive)
  (set-buffer "*svk-log-edit*")
  (erase-buffer))

(defun svk-log-edit-insert-files-to-commit ()
  (interactive)
  (svk-log-edit-remove-comment-lines)
  (let ((buf-size (- (point-max) (point-min))))
    (save-excursion
      (goto-char (point-min))
      (insert "## Lines starting with '## ' will be removed from the log message.\n")
      (insert "## File(s) to commit"
              (if svk-status-recursive-commit " recursively" "") ":\n")
      (let ((file-list svk-status-files-to-commit))
        (while file-list
          (insert (concat "## " (svk-status-line-info->filename (car file-list)) "\n"))
          (setq file-list (cdr file-list)))))
    (when (= 0 buf-size)
      (goto-char (point-max)))))

(defun svk-log-edit-remove-comment-lines ()
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (flush-lines "^## .*")))


;; --------------------------------------------------------------------------------
;; svk-log-view-mode:
;; --------------------------------------------------------------------------------

(defvar svk-log-view-mode-map () "Keymap used in `svk-log-view-mode' buffers.")
(put 'svk-log-view-mode-map 'risky-local-variable t) ;for Emacs 20.7

(when (not svk-log-view-mode-map)
  (setq svk-log-view-mode-map (make-sparse-keymap))
  (suppress-keymap svk-log-view-mode-map)
  (define-key svk-log-view-mode-map (kbd "p") 'svk-log-view-prev)
  (define-key svk-log-view-mode-map (kbd "n") 'svk-log-view-next)
  (define-key svk-log-view-mode-map (kbd "=") 'svk-log-view-diff)
  (define-key svk-log-view-mode-map (kbd "e") 'svk-log-edit-log-entry)
  (define-key svk-log-view-mode-map (kbd "q") 'bury-buffer))

(easy-menu-define svk-log-view-mode-menu svk-log-view-mode-map
"'svk-log-view-mode' menu"
                  '("SVK-LogView"
                    ["Show Changeset" svk-log-view-diff t]
                    ["Edit log message" svk-log-edit-log-entry t]))

(defvar svk-log-view-font-lock-keywords
  '(("^r.+" . font-lock-keyword-face)
  "Keywords in svk-log-view-mode."))
(put 'svk-log-view-font-lock-keywords 'risky-local-variable t) ;for Emacs 20.7


(define-derived-mode svk-log-view-mode fundamental-mode "svk-log-view"
  "Major Mode to show the output from svk log.
Commands:
\\{svk-log-view-mode-map}
"
  (use-local-map svk-log-view-mode-map)
  (easy-menu-add svk-log-view-mode-menu)
  (set (make-local-variable 'font-lock-defaults) '(svk-log-view-font-lock-keywords t)))

(defun svk-log-view-next ()
  (interactive)
  (when (re-search-forward "^r[0-9]+" nil t)
    (beginning-of-line 3)))

(defun svk-log-view-prev ()
  (interactive)
  (when (re-search-backward "^r[0-9]+" nil t 2)
    (beginning-of-line 3)))

(defun svk-log-revision-at-point ()
  (save-excursion
    (re-search-backward "^r\\([0-9]+\\)")
    (svk-match-string-no-properties 1)))

(defun svk-log-view-diff (arg)
  "Show the changeset for a given log entry.
When called with a prefix argument, ask the user for the revision."
  (interactive "P")
  (let* ((upper-rev (svk-log-revision-at-point))
        (lower-rev (number-to-string (- (string-to-number upper-rev) 1)))
        (rev-arg (concat lower-rev ":" upper-rev)))
    (when arg
      (setq rev-arg (read-string "Revision for changeset: " rev-arg)))
    (svk-run-svk nil t 'diff "diff" (concat "-r" rev-arg))
    (svk-status-activate-diff-mode)))

(defun svk-log-edit-log-entry ()
  "Edit the given log entry."
  (interactive)
  (let ((rev (svk-log-revision-at-point))
        (log-message))
    (svk-run-svk nil t 'propget-parse "propget" "--revprop" (concat "-r" rev) "svn:log")
    (save-excursion
      (set-buffer "*svk-process*")
      (setq log-message (if (> (point-max) 1)
                            (buffer-substring (point-min) (- (point-max) 1))
                          "")))
    (svk-status-pop-to-commit-buffer)
    ;; If the buffer has been narrowed, `svk-log-edit-done' will use
    ;; only the accessible part.  So we need not erase the rest here.
    (delete-region (point-min) (point-max))
    (insert log-message)
    (goto-char (point-min))
    (setq svk-log-edit-update-log-entry rev)))

;; --------------------------------------------------------------------------------
;; svk status persistent options
;; --------------------------------------------------------------------------------

(defun svk-status-base-dir ()
  (setq base-dir (expand-file-name default-directory))
  base-dir)

(defun svk-status-save-state ()
  (interactive)
  (let ((buf (find-file (concat (svk-status-base-dir) "++psvk.state"))))
    (erase-buffer)        ;Widen, because we'll save the whole buffer.
    (setq svk-status-options
          (list
           (list "svk-trac-project-root" svk-trac-project-root)
           (list "sort-status-buffer" svk-status-sort-status-buffer)
           (list "elide-list" svk-status-elided-list)
           (list "module-name" svk-status-module-name)))
    (insert (pp-to-string svk-status-options))
    (save-buffer)
    (kill-buffer buf)))

(defun svk-status-load-state (&optional no-error)
  (interactive)
  (let ((file (concat (svk-status-base-dir) "++psvk.state")))
    (if (file-readable-p file)
        (with-temp-buffer
          (insert-file-contents file)
          (setq svk-status-options (read (current-buffer)))
          (setq svk-status-sort-status-buffer
                (nth 1 (assoc "sort-status-buffer" svk-status-options)))
          (setq svk-trac-project-root
                (nth 1 (assoc "svk-trac-project-root" svk-status-options)))
          (setq svk-status-elided-list
                (nth 1 (assoc "elide-list" svk-status-options)))
          (setq svk-status-module-name
                (nth 1 (assoc "module-name" svk-status-options)))
          (when (and (interactive-p) svk-status-elided-list (svk-status-apply-elide-list)))
          (message "psvk.el: loaded %s" file))
      (unless no-error (error "psvk.el: %s is not readable." file)))))

(defun svk-status-toggle-sort-status-buffer ()
  "If you turn off sorting, you can speed up M-x svk-status.
However, the buffer is not correct sorted then.
This function will be removed again, when a faster parsing and
display routine for svk-status is available."
  (interactive)
  (setq svk-status-sort-status-buffer (not svk-status-sort-status-buffer))
  (message "The %s buffer will be%s sorted." svk-status-buffer-name
           (if svk-status-sort-status-buffer "" " not")))

(defun svk-status-toggle-display-full-path ()
  "Toggle displaying the full path in the `svk-status-buffer-name' buffer"
  (interactive)
  (setq svk-status-display-full-path (not svk-status-display-full-path))
  (message "The %s buffer will%s use full path names." svk-status-buffer-name
           (if svk-status-display-full-path "" " not"))
  (svk-status-update))

(defun svk-status-set-trac-project-root ()
  (interactive)
  (setq svk-trac-project-root
        (read-string "Trac project root (e.g.: http://projects.edgewall.com/trac/): "
                     svk-trac-project-root))
  (when (yes-or-no-p "Save the new setting for svk-trac-project-root to disk? ")
    (svk-status-save-state)))

(defun svk-status-set-module-name ()
  "Interactively set svk-status-module-name."
  (interactive)
  (setq svk-status-module-name
        (read-string "Short Unit Name (e.g.: MyProject): "
                     svk-status-module-name))
  (when (yes-or-no-p "Save the new setting for svk-status-module-name to disk? ")
    (svk-status-save-state)))

(defun svk-browse-url (url)
  "Call `browse-url', using `svk-browse-url-function'."
  (let ((browse-url-browser-function (or svk-browse-url-function
                                         browse-url-browser-function)))
    (browse-url url)))

;; --------------------------------------------------------------------------------
;; svk status trac integration
;; --------------------------------------------------------------------------------
(defun svk-trac-browse-timeline ()
  "Open the trac timeline view for the current svk repository."
  (interactive)
  (unless svk-trac-project-root
    (svk-status-set-trac-project-root))
  (svk-browse-url (concat svk-trac-project-root "timeline")))

(defun svk-trac-browse-changeset (changeset-nr)
  "Show a changeset in the trac issue tracker."
  (interactive (list (read-number "Browse changeset number: " (number-at-point))))
  (unless svk-trac-project-root
    (svk-status-set-trac-project-root))
  (svk-browse-url (concat svk-trac-project-root "changeset/" (number-to-string changeset-nr))))

(defun svk-trac-browse-ticket (ticket-nr)
  "Show a ticket in the trac issue tracker."
  (interactive (list (read-number "Browse ticket number: " (number-at-point))))
  (unless svk-trac-project-root
    (svk-status-set-trac-project-root))
  (svk-browse-url (concat svk-trac-project-root "ticket/" (number-to-string ticket-nr))))

;;;------------------------------------------------------------
;;; resolve conflicts using ediff
;;;------------------------------------------------------------
(defun svk-resolve-conflicts-ediff (&optional name-A name-B)
  "Invoke ediff to resolve conflicts in the current buffer.
The conflicts must be marked with rcsmerge conflict markers."
  (interactive)
  (let* ((found nil)
         (file-name (file-name-nondirectory buffer-file-name))
         (your-buffer (generate-new-buffer
                       (concat "*" file-name
                               " " (or name-A "WORKFILE") "*")))
         (other-buffer (generate-new-buffer
                        (concat "*" file-name
                                " " (or name-B "CHECKED-IN") "*")))
         (result-buffer (current-buffer)))
    (save-excursion
      (set-buffer your-buffer)
      (erase-buffer)
      (insert-buffer-substring result-buffer)
      (goto-char (point-min))
      (while (re-search-forward "^<<<<<<< .mine\n" nil t)
        (setq found t)
        (replace-match "")
        (if (not (re-search-forward "^=======\n" nil t))
            (error "Malformed conflict marker"))
        (replace-match "")
        (let ((start (point)))
          (if (not (re-search-forward "^>>>>>>> .r[0-9]+\n" nil t))
              (error "Malformed conflict marker"))
          (delete-region start (point))))
      (if (not found)
          (progn
            (kill-buffer your-buffer)
            (kill-buffer other-buffer)
            (error "No conflict markers found")))
      (set-buffer other-buffer)
      (erase-buffer)
      (insert-buffer-substring result-buffer)
      (goto-char (point-min))
      (while (re-search-forward "^<<<<<<< .mine\n" nil t)
        (let ((start (match-beginning 0)))
          (if (not (re-search-forward "^=======\n" nil t))
              (error "Malformed conflict marker"))
          (delete-region start (point))
          (if (not (re-search-forward "^>>>>>>> .r[0-9]+\n" nil t))
              (error "Malformed conflict marker"))
          (replace-match "")))
      (let ((config (current-window-configuration))
            (ediff-default-variant 'default-B))

        ;; Fire up ediff.

        (set-buffer (ediff-merge-buffers your-buffer other-buffer))

        ;; Ediff is now set up, and we are in the control buffer.
        ;; Do a few further adjustments and take precautions for exit.

        (make-local-variable 'svk-ediff-windows)
        (setq svk-ediff-windows config)
        (make-local-variable 'svk-ediff-result)
        (setq svk-ediff-result result-buffer)
        (make-local-variable 'ediff-quit-hook)
        (setq ediff-quit-hook
              (lambda ()
                (let ((buffer-A ediff-buffer-A)
                      (buffer-B ediff-buffer-B)
                      (buffer-C ediff-buffer-C)
                      (result svk-ediff-result)
                      (windows svk-ediff-windows))
                  (ediff-cleanup-mess)
                  (set-buffer result)
                  (erase-buffer)
                  (insert-buffer-substring buffer-C)
                  (kill-buffer buffer-A)
                  (kill-buffer buffer-B)
                  (kill-buffer buffer-C)
                  (set-window-configuration windows)
                  (message "Conflict resolution finished; you may save the buffer"))))
        (message "Please resolve conflicts now; exit ediff when done")
        nil))))

(defun svk-resolve-conflicts (filename)
  (let ((buff (find-file-noselect filename)))
    (if buff
        (progn (switch-to-buffer buff)
               (svk-resolve-conflicts-ediff))
      (error "can not open file %s" filename))))

(defun svk-status-resolve-conflicts ()
  "Resolve conflict in the selected file"
  (interactive)
  (let ((file-info (svk-status-get-line-information)))
    (or (and file-info
             (= ?C (svk-status-line-info->filemark file-info))
             (svk-resolve-conflicts
              (svk-status-line-info->full-path file-info)))
        (error "can not resolve conflicts at this point"))))

;; --------------------------------------------------------------------------------
;; svk status profiling
;; --------------------------------------------------------------------------------
;;; Note about profiling psvk:
;;  (load-library "elp")
;;  M-x elp-reset-all
;;  (elp-instrument-package "svk-")
;;  M-x svk-status
;;  M-x elp-results

(defun svk-status-elp-init ()
  (interactive)
  (require 'elp)
  (elp-reset-all)
  (elp-instrument-package "svk-")
  (message "Run the desired svk command (e.g. M-x svk-status), then use M-x elp-results."))


(provide 'psvk)

;; Local Variables:
;; indent-tabs-mode: nil
;; End:
;;; psvk.el ends here
