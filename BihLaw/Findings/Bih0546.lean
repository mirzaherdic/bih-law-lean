import BihLaw.Defects

/-!
# BIH-0546: a public call "ukoliko u postupku sudjeluje više od 10 stranaka iz stava (2) ovog člana", where st. 2 reads "Briše se."

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26; the official consolidated text 8/25 with the amending law 8/26 applied by hand in
`corpus/`, which did not touch čl. 71a), čl. 71a st. 6: "Izuzetno, ukoliko u postupku sudjeluje više od 10
stranaka iz stava (2) ovog člana, organ kod kojeg se vodi postupak izdavanja urbanističke saglasnosti poziva
stranke radi uvida u idejni projekat putem javnog poziva." St. 2 reads in full "Briše se." (inserted by 8/13 and
deleted by 3/16, as `documentation/leads/mh-598-usk-spatial-history.md` records; the deleted text is not in
`corpus/` and is not used here).

**The reading.** The finding rests on the **strict reading** the project takes for the formula (BIH-0408): "stranka
iz stava (2)" is a party the paragraph names or describes. St. 2 describes no one, so no party is one "iz stava
(2)", their number is always 0, and "više od 10" never holds. On the **loose reading** ("stranke iz stava (2)" as
the parties st. 2 used to list, i.e. the parties to the procedure) st. 6 has cases (`loose_live`, a procedure with
eleven parties). The loose reading takes its meaning from a text the law no longer contains; it is stated, not
taken.
-/

namespace BihLaw.Findings.Bih0546

open BihLaw

/-- The paragraphs of čl. 71a a reference "stranke iz stava (N)" could point to. -/
inductive Paragraph where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8 | st9
  deriving DecidableEq

/-- The kinds of participant čl. 71a names: the investor (st. 8, "investitor"), the Municipality or the Canton
(st. 3, "Općina, odnosno Kanton"), and any other party. -/
inductive Kind where
  | investor
  | municipalityOrCanton
  | other
  deriving DecidableEq

/-- Whether paragraph `p` names or describes parties of kind `k`. St. 2 ("Briše se.") describes none; st. 3
describes the Municipality or the Canton (with its condition, BIH-0545); no other paragraph of čl. 71a says who
is a party (st. 1, 4–9 speak of "stranke u postupku" without saying who they are). -/
def describes : Paragraph → Kind → Bool
  | .st3, .municipalityOrCanton => true
  | _, _ => false

/-- An urban-planning-consent procedure: the kinds of its parties, one entry per party. -/
structure Procedure where
  parties : List Kind

/-- "stranke iz stava (`p`)" on the strict reading: the parties of a kind paragraph `p` describes. -/
def fromStrict (p : Paragraph) (s : Procedure) : Nat :=
  (s.parties.filter (describes p)).length

/-- On the loose reading: every party to the procedure. -/
def fromLoose (_ : Paragraph) (s : Procedure) : Nat :=
  s.parties.length

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 71a st. 6 (quoted above), with "stranke iz stava (2)" counted by `count`.

Conditions encoded: an urban-planning-consent procedure (the situation type) in which more than 10 parties "iz
stava (2)" take part. No exception is written elsewhere ("Izuzetno" marks st. 6 as an exception to the
invitations of st. 5; it adds no condition). Conduct: the authority invites the parties to inspect the conceptual
design by a public call. -/
def publicCallWith (count : Paragraph → Procedure → Nat) : Norm Procedure Bool :=
  { source := src "čl. 71a st. 6",
    enacted := 20110705,
    scope := fun s => 10 < count .st2 s,
    deontic := .duty fun _ call => call = true }

/-- The article as written, on the strict reading. -/
def publicCall : Norm Procedure Bool := publicCallWith fromStrict

/-- No party is one "iz stava (2)", whatever the procedure. -/
theorem none_from_st2 (s : Procedure) : fromStrict .st2 s = 0 := by
  simp [fromStrict, describes]

/-- St. 2 describes no party, so more than ten parties "iz stava (2)" never take part: the condition of st. 6
holds in no procedure. -/
theorem defect : DeadRule publicCall := by
  intro s h
  have h' : 10 < fromStrict .st2 s := h
  rw [none_from_st2] at h'
  exact absurd h' (by decide)

/-- Eleven parties other than the investor and the local unit. -/
def elevenParties : Procedure := { parties := List.replicate 11 .other }

/-- Control: on the loose reading a procedure with eleven parties falls under st. 6, so the rule lives. -/
theorem loose_live : ¬ DeadRule (publicCallWith fromLoose) :=
  not_deadRule_of_scope (s := elevenParties) (show 10 < 11 by decide)

end BihLaw.Findings.Bih0546
