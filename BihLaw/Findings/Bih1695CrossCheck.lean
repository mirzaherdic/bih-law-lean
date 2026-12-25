import BihLaw.Defeasible

/-!
# BIH-1695, cross-check (MH-1511)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An appeal against a second-instance decision on an identity card: the state Zakon o ličnoj karti čl. 7 st. 4 gives one,
to the Ministry of Civil Affairs (MCP); the state Zakon o upravnom postupku (ZUP) čl. 15 st. 3 gives none.

The collision itself is plain. What decides the finding is the relation of the two laws, on which the ZUP has two
clauses:

* čl. 2: a special law may regulate single questions of procedure differently 'samo izuzetno … ako je to nužno …, s tim
  da ne mogu biti protivna načelima ovog zakona'. Čl. 15 stands in the chapter 'OSNOVNA NAČELA'.
* čl. 3: 'U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog zakona'.

`conflict` reads čl. 3 within the limit of čl. 2. It also holds if both clauses are given effect
(`conflict_both_clauses`), if neither is (`conflict_no_clause`: the special law is the earlier one), and whatever date
čl. 7 st. 4 is given (`conflict_any_date`). Only čl. 3 read without the limit of čl. 2 takes the special law's side: then
the ZUP itself yields (`art3_alone_points_to_special`), and the pair is settled if čl. 7 st. 4 is also dated to the
amendment 56/08, after the ZUP (`settled_if_art3_alone_and_later`).
-/

namespace BihLaw.Findings.Bih1695CrossCheck

/-- What the decision under appeal is about. -/
inductive Matter where
  /-- 'izdavanje, poništavanje i zamjena lične karte državljana BiH' (Zakon o ličnoj karti čl. 7 st. 1 and 3) -/
  | identityCard
  /-- another administrative matter 'u nadležnosti institucija Bosne i Hercegovine' (ZUP čl. 1 st. 1) -/
  | otherStateMatter
  /-- a matter outside that competence -/
  | nonStateMatter
  deriving DecidableEq

/-- A decision in an administrative matter and its party. -/
structure Decision where
  matter : Matter
  /-- 'doneseno u drugom stepenu', 'odluka drugostepenog organa' -/
  secondInstance : Bool
  /-- 'stranka nezadovoljna odlukom' -/
  partyDissatisfied : Bool

/-- What the party does. -/
inductive Conduct where
  | appeals
  | doesNotAppeal
  deriving DecidableEq

/-- ZUP čl. 1 st. 1: the law governs matters 'koje su u nadležnosti institucija Bosne i Hercegovine'. The appeal of
čl. 7 st. 4 is one: a state law gives it, and a state ministry (MCP) receives it and decides whether it is admissible.
This holds whichever body (of a canton, the RS or Brčko) decided before. -/
def Matter.underStateZup : Matter → Prop
  | .identityCard => True
  | .otherStateMatter => True
  | .nonStateMatter => False

/-- čl. 7 st. 4: 'Stranka nezadovoljna odlukom drugostepenog organa može uložiti žalbu Ministarstvu civilnih poslova
BiH'. The second-instance body is that of st. 3, for 'izdavanje, poništavanje i zamjenu lične karte državljana BiH'.
St. 4 is of the base law, 32/01 (28. 12. 2001, in force 30 days later, čl. 42); 56/08 rewrote st. 1 and 3 and changed only the name of
the ministry in st. 4. -/
def idCardLaw : Norm Decision Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article := "čl. 7 st. 4" }
    enacted := 20020127
    scope := fun s => s.matter = .identityCard ∧ s.secondInstance = true ∧ s.partyDissatisfied = true
    deontic := .permission fun _ c => c = .appeals }

/-- čl. 15 st. 3: 'Protiv rješenja donesenog u drugom stepenu, žalba nije dopuštena', in the matters of čl. 1 st. 1.
29/02 was published on 12. 10. 2002 and entered into force on the eighth day (čl. 295). No priority clause here; the
norms below add them. -/
def zupBare : Norm Decision Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 15 st. 3" }
    enacted := 20021020
    scope := fun s => s.matter.underStateZup ∧ s.secondInstance = true
    deontic := .duty fun _ c => c ≠ .appeals }

/-- With čl. 2: a special law's rules of procedure 'ne mogu biti protivna načelima ovog zakona', and čl. 15 is one of the
'OSNOVNA NAČELA' (chapter I). Čl. 3 is read within that limit and so gives no priority against čl. 15. -/
def zup : Norm Decision Conduct :=
  { zupBare with overrides := fun src => src.act = "Zakon o ličnoj karti državljana Bosne i Hercegovine" }

/-- With čl. 2 and čl. 3 each given effect on its own words. -/
def zupBoth : Norm Decision Conduct :=
  { zup with yields := fun src => src.act = "Zakon o ličnoj karti državljana Bosne i Hercegovine" }

/-- With čl. 3 alone, as if čl. 2 set no limit for a principle. -/
def zupArt3 : Norm Decision Conduct :=
  { zupBare with yields := fun src => src.act = "Zakon o ličnoj karti državljana Bosne i Hercegovine" }

/-- The second-instance decision of a cantonal ministry of the interior refusing an identity card; the applicant is
dissatisfied with it. -/
def refusal : Decision := { matter := .identityCard, secondInstance := true, partyDissatisfied := true }

/-- The special law's conditions are strictly narrower. -/
theorem idCardLaw_narrower :
    (∀ t, idCardLaw.scope t → zupBare.scope t) ∧ ∃ t, zupBare.scope t ∧ ¬ idCardLaw.scope t := by
  refine ⟨?_, ⟨.otherStateMatter, true, true⟩, ⟨trivial, rfl⟩, ?_⟩
  · intro t ⟨hm, h2, _⟩
    exact ⟨by rw [hm]; trivial, h2⟩
  · intro h
    exact absurd h.1 (by decide)

theorem special : PrevailsBy .specialis idCardLaw zup := ⟨rfl, rfl, idCardLaw_narrower⟩

theorem general_later : PrevailsBy .posterior zup idCardLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The dissatisfied applicant may appeal to the MCP under čl. 7 st. 4; under čl. 15 st. 3 the same appeal is not
allowed. The identity card law is the special one; the ZUP is the later one and claims priority for its principles. -/
theorem conflict : GenuineConflict idCardLaw zup :=
  ⟨refusal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .appeals, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior special general_later⟩

/-- Neither clause: earlier special against later general. -/
theorem conflict_no_clause : GenuineConflict idCardLaw zupBare :=
  ⟨refusal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .appeals, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior (a := idCardLaw) (b := zupBare) ⟨rfl, rfl, idCardLaw_narrower⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Both clauses: they point opposite ways. -/
theorem conflict_both_clauses : GenuineConflict idCardLaw zupBoth :=
  ⟨refusal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .appeals, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (.inl rfl)⟩

/-- The conflict does not rest on the date: with čl. 7 st. 4 dated to 56/08 (in force 2008), the limit of čl. 2 still
points against *lex specialis* and *lex posterior*. -/
theorem conflict_any_date (d : Nat) : GenuineConflict { idCardLaw with enacted := d } zup :=
  ⟨refusal,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .appeals, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .specialis ⟨rfl, rfl, idCardLaw_narrower⟩⟩

/-- Čl. 3 without the limit of čl. 2: an express clause gives way to the special law. -/
theorem art3_alone_points_to_special : PrevailsBy .express idCardLaw zupArt3 := .inl rfl

/-- That reading, with čl. 7 st. 4 dated after the ZUP: nothing points to the ZUP and the special law applies. -/
theorem settled_if_art3_alone_and_later (d : Nat) (h : 20021020 < d) :
    Settled { idCardLaw with enacted := d } zupArt3 := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, ht, hn⟩ := idCardLaw_narrower.2
    exact hn (hp.2.2.1 t ht)
  | posterior => exact Nat.lt_asymm h hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (show ¬ Rank.law.Above Rank.law by decide)
    · exact absurd h (show Rank.law ≠ Rank.constitution by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1695CrossCheck
