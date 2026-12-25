import BihLaw.Defeasible

/-!
# BIH-1733, cross-check (MH-1533)

Second, independent formalization, written from the claim and the articles without the first module.

The Zakon o jedinstvenom matičnom broju lets a party appeal a second-instance decision on the personal number (JMB)
to the Ministry of Civil Affairs (čl. 3 st. 4). The Zakon o upravnom postupku says no appeal lies against a
second-instance decision (čl. 15 st. 3), as one of its basic principles, from which special laws may not depart (čl. 2).

The special law is the earlier one, the general law the later one, so *lex specialis* and *lex posterior* point
opposite ways.
-/

namespace BihLaw.Findings.Bih1733CrossCheck

/-- What the decision is about. -/
inductive Matter where
  /-- Determining, annulling or exchanging a JMB (čl. 3 st. 1 and 3 of the Zakon o jedinstvenom matičnom broju). -/
  | personalNumber
  /-- Another administrative matter within the competence of the institutions of BiH. -/
  | otherState
  /-- An administrative matter outside that competence. -/
  | outsideState
  deriving DecidableEq

inductive Instance where
  | first
  | second
  deriving DecidableEq

/-- A party holding a decision given in an administrative procedure. -/
structure Decision where
  matter : Matter
  givenAt : Instance
  /-- 'Stranka nezadovoljna odlukom' -/
  partyDissatisfied : Bool

inductive Step where
  | appealToMinistry
  | noAppeal
  deriving DecidableEq

/-- The matters of čl. 1 st. 1 of the Zakon o upravnom postupku: "upravnim stvarima koje su u nadležnosti institucija
Bosne i Hercegovine", decided by the organs of administration of BiH; st. 2 adds legal persons with public powers.
The JMB is one of them: a state law governs it, the third-instance appeal is decided by a ministry of BiH, which
decides on its admissibility under this law, and that ministry supervises the authorities' acts (čl. 55 st. 1). Čl. 3
st. 1 says of the authority in the Brčko District that it 'funkcionalno djeluje kao državna institucija'. -/
def Matter.InStateCompetence (m : Matter) : Prop := m ≠ .outsideState

/-- Čl. 3 st. 4: "Stranka nezadovoljna odlukom drugostepenog organa može uložiti žalbu Ministarstvu civilnih poslova
BiH – MCP." The second-instance authority is that of st. 3 ("rješava kao drugostepeni organ u žalbenom postupku … za
određivanje, poništavanje i zamjenu JMB"). The paragraph stands since 32/01 (63/08 čl. 14 only changed the
ministry's name), published on 28. 12. 2001 and in force 90 days later (čl. 57). -/
def furtherAppeal : Norm Decision Step :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju",
        gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := "čl. 3 st. 4" }
    enacted := 20020328
    scope := fun s => s.matter = .personalNumber ∧ s.givenAt = .second ∧ s.partyDissatisfied = true
    deontic := .permission fun _ c => c = .appealToMinistry }

/-- Čl. 15 st. 3: "Protiv rješenja donesenog u drugom stepenu, žalba nije dopuštena." 29/02 was published on
12. 10. 2002 and entered into force on the eighth day (čl. 295).

No `yields`: čl. 3 sends an area with a special procedure to its own law, but under čl. 2 a special law may regulate
single questions otherwise only "s tim da ne mogu biti protivna načelima ovog zakona", and čl. 15 stands among the
'Osnovna načela'. `conflict_if_yields` shows the result does not depend on this. -/
def noFurtherAppeal : Norm Decision Step :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 15 st. 3" }
    enacted := 20021020
    scope := fun s => s.matter.InStateCompetence ∧ s.givenAt = .second
    deontic := .duty fun _ c => c ≠ .appealToMinistry }

/-- The same norm if čl. 3 were read as giving way to the special law also here. -/
def noFurtherAppealYielding : Norm Decision Step :=
  { noFurtherAppeal with yields := fun src => src.act = "Zakon o jedinstvenom matičnom broju" }

def witness : Decision := { matter := .personalNumber, givenAt := .second, partyDissatisfied := true }

theorem moreSpecific : MoreSpecific furtherAppeal noFurtherAppeal := by
  refine ⟨?_, { witness with matter := .otherState }, ⟨by simp [Matter.InStateCompetence], rfl⟩, ?_⟩
  · intro t ⟨hm, hi, _⟩
    exact ⟨by simp [Matter.InStateCompetence, hm], hi⟩
  · intro ⟨h, _⟩
    cases h

theorem specialis : PrevailsBy .specialis furtherAppeal noFurtherAppeal := ⟨rfl, rfl, moreSpecific⟩

theorem posterior : PrevailsBy .posterior noFurtherAppeal furtherAppeal :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem collide : Collide furtherAppeal noFurtherAppeal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
   Norm.applies_of_no_exceptions rfl ⟨by simp [witness, Matter.InStateCompetence], rfl⟩,
   .appealToMinistry, rfl, fun h => h rfl⟩

/-- The competent authority has decided on appeal, at second instance, about the annulment of a party's JMB, and the
party is dissatisfied. Čl. 3 st. 4 allows an appeal to the Ministry of Civil Affairs; čl. 15 st. 3 says none is
allowed against a second-instance decision. The special law is the earlier and the general law the later, so neither
is settled over the other. -/
theorem conflict : GenuineConflict furtherAppeal noFurtherAppeal :=
  ⟨witness, collide, unsettled_specialis_posterior specialis posterior⟩

/-- Even if the general law is read as yielding to the special one, *lex posterior* still points to the general law,
so the pair stays unsettled. -/
theorem conflict_if_yields : GenuineConflict furtherAppeal noFurtherAppealYielding :=
  ⟨witness, collide, unsettled_specialis_posterior (a := furtherAppeal) (b := noFurtherAppealYielding)
    specialis posterior⟩

end BihLaw.Findings.Bih1733CrossCheck
