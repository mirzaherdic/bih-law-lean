import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1322: dismissal in Kanton 10 of a worker unfit for more than six months for whom there is no other work: only with the consent of the works council or union (K10 čl. 72 st. 4) vs after consultations with the works council (FBiH čl. 72 st. 4)

Formalized in MH-1002. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"; the corpus's consolidation, not an official one).

* K10 čl. 72 st. 4: 'Ukoliko ne postoji mogućnost raspoređivanja iz stavka 3. ovoga članka, poslodavac može, samo uz prethodnu
  suglasnost vijeća uposlenika, odnosno sindikata otkazati ugovor o radu radniku.' St. 5 and 6: where the consent is refused, arbitration
  decides, and a judgment may replace the consent.
* FBiH čl. 72 st. 4: 'Ukoliko ne postoji mogućnost raspoređivanja iz stava 3. ovog člana, poslodavac može, nakon provedenih konsultacija
  sa vijećem zaposlenika, otkazati radniku ugovor o radu.'
* St. 3 of both: the worker was temporarily unfit for more than six months and cannot return to the earlier work or other suitable work.

**Readings.** 'može, samo uz prethodnu suglasnost' forbids the dismissal without consent. 'nakon provedenih konsultacija' allows it once
the consultations are held, whatever the council says: the federal law itself writes 'samo uz prethodnu saglasnost' where it wants
consent (čl. 74 st. 1), for a worker with changed working ability.

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Neither general labour law is a 'drugi zakon' for the other (decided for all MH-973 candidates in MH-1001,
BIH-1320, and followed here): the federal law names 'propis kantona' beside 'zakon' wherever it gives way to a canton (čl. 33, 40 st. 1,
53 st. 6, 63 st. 1, 81), and orders the cantons to align their regulations with it (čl. 181); the cantonal law copies the clause and
names the federal labour law where it means it (čl. 43 st. 5). So neither norm `yields`. The clause covers special laws, encoded as
an exception to both norms. If the same words made both laws yield, the conflict would stand (`conflict_if_both_yield`); it would be
settled only if one yielded and the other did not. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a dismissal on the ground of čl. 72 st. 4 only. Dismissal for a breach of duties (čl. 97) is another ground.
* Other articles of the federal law forbid or condition the dismissal of some of these workers. Each is an exception to the federal
  permission: čl. 60 st. 1 (pregnancy, maternity leave), čl. 71 st. 1 (an injury at work), čl. 74 st. 1 (changed working ability), čl. 103 st. 1
  (a union representative). None applies to the witness.
* An arbitral award or a judgment that replaces the consent counts as consent under K10 (st. 5 and 6).
-/

namespace BihLaw.Findings.Bih1322

/-- A worker in Kanton 10 whom the employer means to dismiss after a long unfitness for work. -/
structure Case where
  /-- Unfit for work for more than six months (st. 3). -/
  unfitOverSixMonths : Bool
  /-- The worker can return to the earlier work or other suitable work (st. 3). -/
  canReturn : Bool
  /-- The worker can be assigned to other work by qualification and working ability (st. 3 and 4). -/
  canBeReassigned : Bool
  /-- The consultations with the works council were held (FBiH st. 4). -/
  consulted : Bool
  /-- The works council or union gave its prior consent (K10 st. 4). -/
  consent : Bool
  /-- An arbitral award or a judgment replaces the consent (K10 st. 5 and 6). -/
  consentReplaced : Bool
  /-- Pregnancy, maternity leave or the use of the rights of čl. 63–65 (čl. 60 st. 1). -/
  protectedStatus : Bool
  /-- Still unfit because of an injury at work or an occupational disease (čl. 71 st. 1: 'za vrijeme privremene spriječenosti'; the
  protection ends with the unfitness, clarified in MH-1318). -/
  injuryAtWork : Bool
  /-- 'promijenjena radna sposobnost' (čl. 74 st. 1). -/
  changedAbility : Bool
  /-- A union representative, or one until six months ago (čl. 103 st. 1). -/
  unionRepresentative : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- The conditions of čl. 72 st. 4 with st. 3, the same in both laws. -/
def noOtherWork (s : Case) : Prop :=
  s.unfitOverSixMonths = true ∧ s.canReturn = false ∧ s.canBeReassigned = false

/-- K10 čl. 72 st. 4 (quoted above). Conduct: whether the employer dismisses the worker.

Conditions encoded: more than six months of unfitness, no return, no other work. Exception: čl. 1. Compliant: no dismissal without the
consent or what replaces it. -/
def cantonalConsent : Norm Case Bool :=
  { source := k10Src "čl. 72 st. 4"
    enacted := 20220921
    scope := noOtherWork
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .duty fun s dismisses => dismisses = true → s.consent = true ∨ s.consentReplaced = true }

/-- FBiH čl. 72 st. 4 (quoted above).

Conditions encoded: the same, and the consultations held. Exceptions: čl. 1, 60 st. 1, 71 st. 1, 74 st. 1, 103 st. 1. Allowed: the
dismissal. -/
def federalConsultation : Norm Case Bool :=
  { source := fbihSrc "čl. 72 st. 4"
    scope := fun s => noOtherWork s ∧ s.consulted = true
    exceptions := [specialLaw (fbihSrc "čl. 1"),
      { source := fbihSrc "čl. 60 st. 1", holds := fun s => s.protectedStatus = true },
      { source := fbihSrc "čl. 71 st. 1", holds := fun s => s.injuryAtWork = true },
      { source := fbihSrc "čl. 74 st. 1", holds := fun s => s.changedAbility = true },
      { source := fbihSrc "čl. 103 st. 1", holds := fun s => s.unionRepresentative = true }]
    deontic := .permission fun _ dismisses => dismisses = true }

/-- Unfit for eight months, no other work; the council was consulted and is against the dismissal; nothing replaces its consent. -/
def witness : Case :=
  { unfitOverSixMonths := true, canReturn := false, canBeReassigned := false, consulted := true, consent := false,
    consentReplaced := false, protectedStatus := false, injuryAtWork := false, changedAbility := false,
    unionRepresentative := false, specialLaw := false }

theorem collision : Collide federalConsultation cantonalConsent witness := by
  refine ⟨⟨⟨⟨rfl, rfl, rfl⟩, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, true, rfl, ?_⟩
  · simp [federalConsultation, specialLaw, witness]
  · simp [cantonalConsent, specialLaw, witness]
  · intro h
    rcases h rfl with h | h <;> exact Bool.noConfusion h

/-- A worker in Livno was ill for eight months; there is no work the worker could return or be assigned to. The employer
consulted the works council, which opposes the dismissal; no award or judgment replaces its consent. The federal law allows the
dismissal, the cantonal law forbids it. -/
theorem conflict : GenuineConflict federalConsultation cantonalConsent :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [federalConsultation, cantonalConsent, fbihSrc, k10Src]) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 1 made each law yield to the other, the conflict would stand. -/
theorem conflict_if_both_yield :
    GenuineConflict { federalConsultation with yields := fun src => src.jurisdiction = .canton "10" }
      { cantonalConsent with yields := fun src => src.jurisdiction = .fbih } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- Control: with the consent, or what replaces it, nothing collides. -/
theorem no_collision_with_consent (s : Case) (h : s.consent = true ∨ s.consentReplaced = true) :
    ¬ Collide federalConsultation cantonalConsent s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: for a worker with changed working ability the federal law too asks for consent (čl. 74 st. 1); its čl. 72 st. 4 then
allows nothing. -/
theorem no_collision_changed_ability (s : Case) (h : s.changedAbility = true) :
    ¬ Collide federalConsultation cantonalConsent s :=
  not_collide_of_defeated_left ⟨_, List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))), h⟩

end BihLaw.Findings.Bih1322
