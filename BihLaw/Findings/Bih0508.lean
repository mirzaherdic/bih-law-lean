import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0508: an inspector proposes a two-month extension of a VAT control and the head of the control group consents, with no decision of the Director: the extension may be granted so (Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza čl. 18 st. 7) vs a control of indirect taxes may be extended only by a decision of the Director of the UIO (Zakon o postupku indirektnog oporezivanja čl. 97 st. 2)

Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13; the UIO's copy of 89/05 with 100/13
applied in `corpus/`; 100/13 changes only čl. 10, 11 and 52) and the Pravilnik o kontroli i ograničenoj provjeri
indirektnih poreza (Službeni glasnik BiH 68/16, 84/24; 84/24 changes čl. 6, 12, 19, 23 and 35, not čl. 18), adopted by
the Governing Board of the UIO 'Na osnovu člana 14. Zakona o sistemu indirektnog oporezivanja u Bosni i Hercegovini'
(preamble). The rulebook 'bliže … propisuje … postupak kontrole indirektnih poreza propisan čl. 92. do 102. Zakona o
postupku indirektnog oporezivanja' (čl. 1). Formalized in MH-613.

Dates. Law čl. 97 has the text of 89/05 (in force since 2006, never amended); rulebook čl. 18 has the text of 68/16 (in
force since 2016; 84/24 did not touch it). The witness is in 2026, when both govern.

The texts, read whole.
* Law čl. 97 ('Rok za vršenje radnji kontrole'): '(1) Kontrola indirektnih poreza vrši se bez bilo kakvih odgađanja.
  (2) Rokovi iz člana 60. ne odnose se na postupak kontrole indirektnih poreza. Postupak kontrole indirektnih poreza može
  se produžiti zbog objektivnih okolnosti odlukom direktora UIO.' Čl. 60 st. 1 sets six months for a decision where
  no rule sets a time; st. 2 of čl. 97 takes the control out of it. Čl. 96 st. 1: the taxpayer is told by the control
  order ('nalogom za kontrolu') of the kind and extent of the control.
* Rulebook čl. 18 ('Sadržaj godišnjeg plana i vremenski standardi'): st. 2 and 3 set time standards for a full control
  by the VAT and excise amounts (for example 'do 10 radnih dana'); st. 5 lets the head of the control group set another
  time when the control is assigned; st. 9: 'Vrijeme za vršenje kontrole se određuje u skladu sa vremenskim standardima
  iz stava (2) i (3).' St. 7: 'Rok za vršenje kontrole u okviru šest mjeseci može se produžiti podnošenjem prijedloga od
  strane ovlaštenog lica šefu nadležne grupe za kontrolu. U prijedlogu je neophodno navesti i obrazložiti razloge za
  produženje kontrole i ukoliko ih šef cijeni opravdanim daje suglasnost na dostavljeni prijedlog.' St. 8: 'Ukoliko se
  traži produženje roka za vršenje kontrole duže od šest mjeseci, prijedlog za produženje … dostavlja na odlučivanje
  direktoru UIO.'
* Delegation. Zakon o upravnom postupku (Službeni glasnik BiH 29/02, …, 53/16), which applies to the procedure
  'supsidijarno' (law čl. 2 st. 1: 'Ako ovim zakonom nije drugačije propisano'), čl. 29 st. 2: 'Rukovodilac organa uprave
  može ovlastiti drugu službenu osobu istog organa da rješava u upravnim stvarima iz određene vrste upravnih poslova …';
  st. 3: 'O ovlaštenju službenih osoba iz stava 2. ovog člana, rukovodilac organa uprave dužan je donijeti posebno
  rješenje, koje sadrži lične podatke službenih osoba i obim njihovih ovlaštenja …'. The rulebook names delegates of the
  Director elsewhere ('direktor UIO odnosno lica na koje je prenijeto ovlaštenje', čl. 24 st. 4), not in čl. 18 st. 7.

Readings the proof rests on.
* **Which extension the law means (`Reading`).** Read as the same extension (`Reading.sameExtension`): the only time a
  control has is the one set for it under the rulebook (čl. 18 st. 5, 9, the 'rok za vršenje kontrole'), since the law
  sets none (čl. 97 st. 1, st. 2 first sentence); so 'Postupak kontrole … može se produžiti' is the extension of that
  time, and the rulebook itself calls st. 7's act 'produženje kontrole' and sends the longer ones to the Director 'na
  odlučivanje' (st. 8), the law's own words for the law's power, split by duration. Read as an internal standard only
  (`Reading.internalStandard`): the 'rok' of st. 7 is a planning standard for the inspector's work (čl. 18 is headed
  'Sadržaj godišnjeg plana i vremenski standardi'; st. 4: the time of examining the records at the taxpayer), and
  stretching it is no extension of the 'postupak kontrole' in the law's sense; then st. 7 governs nothing the law does
  and nothing collides (`no_collision_on_internalStandard`). The module proves the conflict on `Reading.sameExtension`.
* Law čl. 97 st. 2 is read as giving the power to extend to the Director alone ('odlukom direktora UIO'): an extension
  not decided by the Director is not one the law allows. 'zbog objektivnih okolnosti' is a further condition of the
  Director's power and plays no part in the collision, which is about who decides.
* The Director may authorise another official by a personal rješenje (ZUP čl. 29 st. 2–3), if that article reaches a
  decision to extend a control at all; where he has authorised the head of the control group so, the head decides as
  the Director's delegate and nothing collides (`no_collision_if_authorised`, the exception of `directorOnly`). The
  rulebook's general rule, made by the Governing Board, is not such a rješenje: it gives the power to every head of a
  control group by office.
* 'ukoliko ih šef cijeni opravdanim daje suglasnost' is the head's own discretion in using the power st. 7 gives him; it
  is read as part of the permission (the head may consent), not as a condition someone else determines.

Modelling choices.
* Situation: a control of indirect taxes whose time is to be extended; whether the extended time goes beyond six months
  (st. 8 'duže od šest mjeseci'); whether the authorised person has sent the head of the group a proposal stating reasons
  (st. 7); whether the Director has authorised the head by a rješenje under ZUP čl. 29. Conduct: whether the control is
  extended, and whether by a decision of the Director.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0508

/-- How the law's 'produžiti' relates to the rulebook's 'rok za vršenje kontrole'. -/
inductive Reading where
  /-- The same extension: the law's extension of the control is the extension of the time set for it. -/
  | sameExtension
  /-- The rulebook's 'rok' is an internal planning standard; stretching it is no extension in the law's sense. -/
  | internalStandard
  deriving Repr, DecidableEq

/-- A control of indirect taxes whose time is to be extended. -/
structure Extension where
  /-- The extended time goes beyond six months (rulebook čl. 18 st. 8, 'duže od šest mjeseci'). -/
  beyondSixMonths : Bool
  /-- The authorised person has sent the head of the control group a proposal stating the reasons (čl. 18 st. 7). -/
  proposalWithReasons : Bool
  /-- The Director has authorised the head of the group, by a personal rješenje, to decide on extensions (ZUP čl. 29
  st. 2–3). -/
  directorAuthorised : Bool
  deriving Repr

/-- What is done. -/
structure Act where
  /-- The control is extended. -/
  extended : Bool
  /-- By a decision of the Director of the UIO. -/
  byDirectorDecision : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza",
    gazette := "Službeni glasnik BiH 68/16, 84/24", article }

/-- ZUP čl. 29 st. 2–3 (with law čl. 2 st. 1): "Rukovodilac organa uprave može ovlastiti drugu službenu osobu istog
organa da rješava u upravnim stvarima iz određene vrste upravnih poslova …"; "… dužan je donijeti posebno rješenje …".
Where the Director has so authorised the head of the group, the head's decision is the Director's. -/
def authorised : Exception Extension :=
  { source := zupSrc "čl. 29 st. 2"
    holds := fun s => s.directorAuthorised = true }

/-- Law čl. 97 st. 2: "Postupak kontrole indirektnih poreza može se produžiti zbog objektivnih okolnosti odlukom
direktora UIO."

Conditions encoded: a control of indirect taxes (every situation of the type). Compliant: the control is not extended,
or it is extended by a decision of the Director. Exception: the Director's authorisation under ZUP čl. 29. -/
def directorOnly : Norm Extension Act :=
  { source := lawSrc "čl. 97 st. 2"
    scope := fun _ => True
    exceptions := [authorised]
    deontic := .duty fun _ a => a.extended = false ∨ a.byDirectorDecision = true }

/-- Rulebook čl. 18 st. 7: "Rok za vršenje kontrole u okviru šest mjeseci može se produžiti podnošenjem prijedloga od
strane ovlaštenog lica šefu nadležne grupe za kontrolu. U prijedlogu je neophodno navesti i obrazložiti razloge za
produženje kontrole i ukoliko ih šef cijeni opravdanim daje suglasnost na dostavljeni prijedlog."

Conditions encoded: on `Reading.sameExtension`, an extension within six months (not beyond, st. 8) on a proposal of the
authorised person stating reasons. Allowed: the control is extended by the head's consent, with no decision of the
Director. On `Reading.internalStandard` the paragraph governs no extension of the procedure. -/
def headConsent (r : Reading) : Norm Extension Act :=
  { source := rulebookSrc "čl. 18 st. 7"
    scope := fun s => r = .sameExtension ∧ s.beyondSixMonths = false ∧ s.proposalWithReasons = true
    deontic := .permission fun _ a => a.extended = true ∧ a.byDirectorDecision = false }

/-- Witness: a two-month extension on the inspector's reasoned proposal; no authorisation of the head by the Director. -/
def witness : Extension :=
  { beyondSixMonths := false, proposalWithReasons := true, directorAuthorised := false }

theorem collide_of (s : Extension) (h6 : s.beyondSixMonths = false) (hp : s.proposalWithReasons = true)
    (ha : s.directorAuthorised = false) : Collide directorOnly (headConsent .sameExtension) s := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, h6, hp⟩, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩
  · intro e he
    simp only [directorOnly, List.mem_singleton] at he
    subst he
    simp [authorised, ha]
  · intro h
    rcases h with h | h <;> exact Bool.noConfusion h

theorem collide : Collide directorOnly (headConsent .sameExtension) witness :=
  collide_of witness rfl rfl rfl

/-- The witness in words: in March 2026 a UIO inspector carrying out a full VAT control set at 10 working days (rulebook
čl. 18 st. 2 tač. c) finds the taxpayer's records incomplete and proposes, with reasons, to extend the control by two
months; the head of the Grupa za reviziju i kontrolu finds the reasons justified and consents. The Director has decided
nothing and has authorised no one. Rulebook čl. 18 st. 7: an extension within six months is granted by the head's
consent, so the extension stands. Law čl. 97 st. 2: the control may be extended by the Director's decision, so an
extension the Director has not decided is not one the law allows. The rulebook allows what the law does not. It is a
bylaw for the law's control procedure (čl. 1) and neither yields, so no reconciling rule decides (*lex superior* names
the law). -/
theorem conflict : GenuineConflict directorOnly (headConsent .sameExtension) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.internalStandard` nothing collides: čl. 18 st. 7 then governs no extension of the procedure. -/
theorem no_collision_on_internalStandard (s : Extension) :
    ¬ Collide directorOnly (headConsent .internalStandard) s := by
  intro ⟨_, ⟨⟨hr, _⟩, _⟩, _⟩
  exact Reading.noConfusion hr

/-- Control: where the Director has authorised the head of the group by a rješenje (ZUP čl. 29), nothing collides. -/
theorem no_collision_if_authorised (r : Reading) (s : Extension) (h : s.directorAuthorised = true) :
    ¬ Collide directorOnly (headConsent r) s :=
  not_collide_of_defeated_left ⟨authorised, List.mem_singleton.2 rfl, h⟩

/-- Control: an extension beyond six months goes to the Director (st. 8); st. 7 does not govern it. -/
theorem no_collision_beyond_six_months (r : Reading) (s : Extension) (h : s.beyondSixMonths = true) :
    ¬ Collide directorOnly (headConsent r) s := by
  intro ⟨_, ⟨⟨_, h6, _⟩, _⟩, _⟩
  rw [h] at h6
  exact Bool.noConfusion h6

end BihLaw.Findings.Bih0508
