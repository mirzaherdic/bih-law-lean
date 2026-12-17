import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0218 (rejected): claims when a land register folio is established: within 60 days of the public announcement, late claims not taken into account (FBiH ZZK čl. 67 st. 3 tač. 4, čl. 68) vs 60 days from learning of the procedure for every person known to the court (čl. 71 st. 1)

Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 19/03, 54/04, 61/22; čl. 67,
68 and 71 as in 19/03, not changed by the amendments). Formalized in MH-476.

čl. 67 st. 3 tač. 4: the announcement calls 'licima koja polažu pravo na priznavanje vlasništva ili drugog prava na
nekretnini da to svoje pravo prijave u roku od 60 dana od dana najave … i to dokažu, jer u protivnom njihovo pravo neće
biti uzeto u obzir prilikom uspostavljanja zemljišnoknjižnog uloška. Na zahtjev lica … rok će se produžiti najmanje za
90 narednih dana …' St. 4: 'Lica koja nisu bila u mogućnosti saznati za najavu postupka uspostavljanja imaju pravo u roku
od 60 dana od dana saznanja za postupak uspostavljanja, ali najduže godinu dana od početka postupka uspostavljanja,
prijaviti svoje vlasništvo ili neko drugo pravo …' St. 5: 'Ako se zainteresirana osoba ne prijavi u tom roku,
zemljišnoknjižni ured vrši uspostavljanje na osnovu postojećih dokaza …'

čl. 71 (heading 'Obavještenje, prigovor') st. 1: 'Sud koji je nadležan za uspostavljanje zemljišne knjige obavijestit
će sve njemu poznate osobe, koje imaju pravo ili pravni interes na nekretninama u toj katastarskoj općini, o tome da su
obavezne da prijave svoja prava kod nadležnog organa uz predočavanje isprava … Za to se ostavlja rok od 60 dana od dana
saznanja za postupak javnog uspostavljanja ali najduže jednu godinu od početka postupka uspostavljanja.'

The decision. čl. 67 st. 3 tač. 4 with st. 4 and 5 is one rule on the time for every claimant: 60 days from the
announcement (longer on request), and for those unable to learn of the announcement 60 days from learning, at most a
year from the start. čl. 71 st. 1 writes a rule for a narrower class: the claimants known to the court, whom it must
notify one by one, and it gives them their own time, counted from learning. Read with the candidate's reading that a
right registered within that time is taken into account (otherwise the time 'left' to known persons would mean
nothing), the two collide for a known person who could have read the announcement but registers after its 60 days and
within 60 days of the court's notice. In one act, rank and legal order, with no clause on priority, the rule for known
claimants governs a strict part of the cases of the rule for all claimants: *lex specialis* settles the pair for
čl. 71 st. 1 (`settled`, `not_genuine`). The text points the same way: if čl. 67 governed known persons too, the time
of čl. 71 st. 1 could decide nothing for them that čl. 67 does not, for a known person unable to learn of the
announcement it is exactly st. 4's time (`art71_repeats_st4`), and for any other it would be overridden wherever it
differs. A known person who misses even the time of čl. 71 is left, like anyone else, to ordinary proceedings (čl. 68)
and to the entry of an objection (čl. 71 st. 4); neither is modelled.

Modelling choices.
* Situation: a claim registering a right (ownership or another right) in the real property whose folio is being
  established, made with documents (both articles ask for proof: 'i to dokažu', 'uz predočavanje isprava'; a claim
  without them is outside the type, for both alike). Persons with only a legal interest register no right and are
  outside the type, for both alike.
* Days are calendar days ('60 dana'); 'najduže godinu dana od početka' is a yes/no field (the claim falls within a year
  of the start), as no rule here needs the length of the year in days.
* Conduct: whether the office takes the registered right into account in establishing the folio.
-/

namespace BihLaw.Findings.Bih0218

/-- A claim registering a right in the establishment procedure. -/
structure Claim where
  /-- The claimant is a person known to the court with a right in real property of the cadastral municipality
  (čl. 71 st. 1: 'sve njemu poznate osobe'). -/
  knownToCourt : Bool
  /-- Calendar days from the announcement to the claim. -/
  daysFromAnnouncement : Nat
  /-- Days by which the time was extended on the claimant's request (čl. 67 st. 3 tač. 4 sentence 2; 0 if none). -/
  extension : Nat
  /-- The claimant was able to learn of the announcement (čl. 67 st. 4). -/
  couldLearn : Bool
  /-- Calendar days from the day the claimant learned of the procedure to the claim. -/
  daysFromLearning : Nat
  /-- The claim falls within a year of the start of the procedure. -/
  withinYearOfStart : Bool
  deriving Repr

/-- Whether the office takes the registered right into account. -/
abbrev TakenIntoAccount := Bool

def zzk : String := "Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := zzk, gazette := "Službene novine Federacije BiH 19/03, 54/04, 61/22"
    article }

/-- The time of čl. 71 st. 1, and of čl. 67 st. 4: 60 days from learning, at most a year from the start. -/
def fromLearning (k : Claim) : Bool := decide (k.daysFromLearning ≤ 60) && k.withinYearOfStart

/-- The time of čl. 67: 60 days from the announcement, with the extension; for those unable to learn of the
announcement, the time of st. 4. -/
def timely67 (k : Claim) : Bool :=
  decide (k.daysFromAnnouncement ≤ 60 + k.extension) || (!k.couldLearn && fromLearning k)

/-- čl. 67 st. 3 tač. 4, st. 4 and st. 5, one rule: "… da to svoje pravo prijave u roku od 60 dana od dana najave … jer u
protivnom njihovo pravo neće biti uzeto u obzir prilikom uspostavljanja zemljišnoknjižnog uloška. Na zahtjev lica …
rok će se produžiti najmanje za 90 narednih dana …" / "Lica koja nisu bila u mogućnosti saznati za najavu … imaju pravo
u roku od 60 dana od dana saznanja …, ali najduže godinu dana od početka postupka uspostavljanja, prijaviti …" / "Ako se
zainteresirana osoba ne prijavi u tom roku, zemljišnoknjižni ured vrši uspostavljanje na osnovu postojećih dokaza …"

Conditions encoded: every claimant ('licima koja polažu pravo na priznavanje vlasništva ili drugog prava'). Compliant:
the right is taken into account exactly when the claim is within the time of čl. 67. -/
def art67 : Norm Claim TakenIntoAccount :=
  { source := src "čl. 67 st. 3 tač. 4, st. 4, st. 5"
    scope := fun _ => True
    deontic := .duty fun k c => c = timely67 k }

/-- čl. 71 st. 1: "Sud … obavijestit će sve njemu poznate osobe, koje imaju pravo ili pravni interes na nekretninama u
toj katastarskoj općini, o tome da su obavezne da prijave svoja prava … Za to se ostavlja rok od 60 dana od dana
saznanja za postupak javnog uspostavljanja ali najduže jednu godinu od početka postupka uspostavljanja."

Conditions encoded: the claimant is known to the court. Compliant (the candidate's reading of 'za to se ostavlja rok'):
a right registered within that time is taken into account; the article says nothing of a later claim. -/
def art71 : Norm Claim TakenIntoAccount :=
  { source := src "čl. 71 st. 1"
    scope := fun k => k.knownToCourt = true
    deontic := .duty fun k c => fromLearning k = true → c = true }

/-- Witness: the announcement is published on 1 March; X, known to the court as co-owner of a parcel, could have read
it but did not and asked for no extension; the court's notice reaches X on 1 July (day 122) and X registers with
documents on 15 August (day 167 from the announcement, 45 from learning), within a year of the start. -/
def witness : Claim :=
  { knownToCourt := true, daysFromAnnouncement := 167, extension := 0, couldLearn := true, daysFromLearning := 45,
    withinYearOfStart := true }

/-- In the witness čl. 67 has the right disregarded and čl. 71 st. 1 has it taken into account. -/
theorem collide : Collide art71 art67 witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => by
      have h1' := h1 (by decide)
      subst h1'
      exact absurd h2 (by decide)⟩

/-- A claimant the court does not know falls under čl. 67 and not čl. 71. -/
def unknownClaimant : Claim := { witness with knownToCourt := false }

theorem art71_moreSpecific : MoreSpecific art71 art67 :=
  ⟨fun _ _ => trivial, ⟨unknownClaimant, trivial, fun h => Bool.noConfusion h⟩⟩

/-- *Lex specialis* settles the pair: čl. 71 st. 1, the rule for claimants known to the court, governs a strict part of
the cases of čl. 67 in the same act, and neither article has a clause on priority. The rejection names this theorem. -/
theorem settled : Settled art71 art67 :=
  settled_specialis_within_act rfl rfl rfl art71_moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the collision is not genuine, in the witness or anywhere. -/
theorem not_genuine : ∀ k, ¬ GenuineConflictAt art71 art67 k :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-- For a person unable to learn of the announcement, the time of čl. 71 st. 1 is already the time of čl. 67 st. 4: if
čl. 67 governed known persons too, čl. 71 would add nothing for them and be overridden for everyone else. -/
theorem art71_repeats_st4 (k : Claim) (h : k.couldLearn = false) (ht : fromLearning k = true) : timely67 k = true := by
  simp [timely67, h, ht]

end BihLaw.Findings.Bih0218
