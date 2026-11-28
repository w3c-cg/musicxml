\version "2.27.5"
% convert to png using: lilypond --png -dresolution=300 -dpixmap-format=pngalpha /path/to/musicxml/docs/src/data/examples/musicxml/notehead-parentheses.ly
\pointAndClickOff

% Like \parenthesize, but draw square brackets instead of parentheses.
#(define (bracket-stencils grob)
   (list (grob-interpret-markup grob
                                (markup #:vcenter #:center-align "["))
         (grob-interpret-markup grob
                                (markup #:vcenter #:center-align "]"))))

bracketify =
#(define-music-function (arg) (symbol-list-or-music?)
   (_i "Tag @var{arg} to be bracketed.")
   (let ((maybe-with-id (if (and (ly:music? arg)
                                 (music-is-of-type? arg 'event-chord))
                            (tweak 'parenthesis-id
                                   (gensym "unique-parenthesis-id")
                                   arg)
                            arg)))
     (once
      (propertyTweak '(Parentheses font-size) 1
        (propertyTweak '(Parentheses stencils) bracket-stencils
          (propertyTweak 'parenthesized #t maybe-with-id))))))

\layout {
  \context {
    \Staff
    printKeyCancellation = ##f
  }
  \context {
    \Score
    autoBeaming = ##f
  }
}
PartPOneVoiceOne = \relative ais' {
  \clef "treble" \time 6/4 \key c \major \parenthesize ais4 \tweak style #'cross
  \bracketify a4. <a \parenthesize c e>4 <\parenthesize a \parenthesize c
    \parenthesize e>4 \parenthesize r4 \parenthesize e8\rest \bar "|."
}


% The score definition
\score {
  <<
    \new Staff = "P1" <<
      \context Staff <<
        \override Staff.BarLine.allow-span-bar = ##f
        \mergeDifferentlyDottedOn
        \mergeDifferentlyHeadedOn
        \context Voice = "PartPOneVoiceOne" {
          \PartPOneVoiceOne
        }
      >>
    >>
  >>
  \layout {}
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 100 }
}

