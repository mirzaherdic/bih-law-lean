import BihLaw.Defeasible

/-!
# BIH-3127: a child adopted by one RS and one FBiH adopter: citizenship of Republika Srpska by agreement or on the RS adopter's report (Zakon o državljanstvu RS čl. 10 st. 2, 3) vs that of the entity of birth, or of residence (Zakon o državljanstvu BiH čl. 28 st. 2)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 8: a child under 18 fully adopted by a citizen of BiH acquires its citizenship. Čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih
  entiteta, dijete će: a) steći državljanstvo entiteta u kojem je rođeno, i b) ako je rođeno u inostranstvu, dijete će: 1) steći državljanstvo entiteta kako
  je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut, dijete će steći: … - u slučaju sticanja potpunim usvajanjem, državljanstvo entiteta u
  kojem ima prebivalište u Bosni i Hercegovini, ili ako mjesto prebivališta ne postoji, državljanstvo entiteta roditelja koji je podnio molbu za upisivanje
  djeteta.'
* RL čl. 10 st. 1: a child under 18 with a foreign citizenship or none, fully adopted by a citizen of Republika Srpska. St. 2: 'Ako je jedan od usvojilaca državljanin Republike
  Srpske, a drugi je državljanin Federacije Bosne i Hercegovine, dijete stiče državljanstvo Republike Srpske ako su oba usvojioca saglasna.' St. 3: 'Ukoliko oba usvojioca nisu
  saglasni da dijete stekne državljanstvo Republike Srpske, a dijete je rođeno ili ima prebivalište na teritoriji Republike Srpske, ili, ukoliko dijete nema prebivalište na
  teritoriji Republike Srpske, dijete stiče državljanstvo Republike Srpske ako je usvojilac koji je prijavio dijete državljanin Republike Srpske.'

**St. 3 is badly built**: the closing condition ('ako je usvojilac koji je prijavio dijete …') may belong to its last case only (`lastCase`, as FBiH čl. 7 st. 3 is worded) or to all
(`allCases`). The witness is of the last case, so the clash stands on both: `conflict`, `conflict_if_report_always_needed`.

**Two pairs.** St. 3: the adopter who reported decides wherever the child does not live in Republika Srpska, while under SL the applicant counts only where the child has no residence in
BiH. St. 2: the adopters' agreement decides wherever the child was born, while under SL it counts only for a birth abroad. For a child born abroad on which the adopters
agree, or who has no residence in BiH, the two laws give the same (`no_collision_abroad_agreed`, `no_collision_abroad_no_residence`).
SL tač. b names 'roditelji' in items 1 and 2; its lead-in and second indent show that adopters are meant too.

**One entity citizenship.** SL čl. 25: those who are citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; RL čl. 29 st. 3: who acquires the citizenship of the Federation loses that of Republika Srpska. No article says outright that a person
cannot have both. If both could be held, the two laws would add up: `no_collision_if_both_can_be_held`. Twin: BIH-2335 (FBiH law).

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3127

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

inductive Place where
  | entity (e : Entity)
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A child under 18, a foreigner or without citizenship, fully adopted by a citizen of the Federation and a citizen of Republika Srpska. -/
structure Child where
  bornIn : Place
  /-- Where the child has its residence. -/
  residence : Place
  /-- The entity citizenship on which the adopters have agreed; `none`: no agreement. -/
  agreement : Option Entity
  /-- The entity citizenship of the adopter who reported the child, or applied for its entry. -/
  applicant : Option Entity
  deriving Repr

/-- Which entity citizenships the child has, as the authorities treat and enter it. Kept apart, so that the premise that a person has only one is visible. -/
structure Holding where
  federation : Bool
  republikaSrpska : Bool
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- RS law on citizenship ("RL"). -/
def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Only the citizenship of the given entity. -/
def onlyThatOf : Entity → Holding
  | .federation => ⟨true, false⟩
  | .republikaSrpska => ⟨false, true⟩

/-- At least the citizenship of the given entity. -/
def atLeastThatOf : Entity → Holding → Prop
  | .federation, c => c.federation = true
  | .republikaSrpska, c => c.republikaSrpska = true

/-- The entity that SL čl. 28 st. 2 names for an adopted child whose adopters are of different entities; `none` where it names none (a birth or a residence in the Distrikt, or
no applicant): there the model lets the state law require nothing. -/
def stateEntity (s : Child) : Option Entity :=
  match s.bornIn with
  | .entity e => some e
  | .brcko => none
  | .abroad =>
    match s.agreement with
    | some e => some e
    | none =>
      match s.residence with
      | .entity e => some e
      | .brcko => none
      | .abroad => s.applicant

/-- SL čl. 28 st. 2 (quoted above), with `content` what it requires. -/
def stateRule (content : Entity → Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2"
    scope := fun s => (stateEntity s).isSome = true
    deontic := .duty fun s c => ∀ e, stateEntity s = some e → content e c }

/-- The reading taken: that entity, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun e c => c = onlyThatOf e

/-- RL čl. 10 st. 2 (quoted above). Condition: both adopters agree on the citizenship of Republika Srpska. -/
def agreementNorm : Norm Child Holding :=
  { source := rsSource "čl. 10 st. 2"
    scope := fun s => s.agreement = some .republikaSrpska
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- RL čl. 10 st. 3 (quoted above), with `cases` the reading of its conditions. The adopters do not both agree on it. -/
def noAgreementRule (cases : Child → Prop) : Norm Child Holding :=
  { source := rsSource "čl. 10 st. 3"
    scope := fun s => s.agreement ≠ some .republikaSrpska ∧ cases s
    deontic := .duty fun _ c => c.republikaSrpska = true }

/-- The report by the RS adopter is needed only where the child does not live in Republika Srpska. -/
def lastCase (s : Child) : Prop :=
  s.bornIn = .entity .republikaSrpska ∨ s.residence = .entity .republikaSrpska ∨
    (s.residence ≠ .entity .republikaSrpska ∧ s.applicant = some .republikaSrpska)

/-- The report by the RS adopter is needed in every case. -/
def allCases (s : Child) : Prop :=
  (s.bornIn = .entity .republikaSrpska ∨ s.residence = .entity .republikaSrpska ∨ s.residence ≠ .entity .republikaSrpska) ∧
    s.applicant = some .republikaSrpska

def noAgreementNorm : Norm Child Holding := noAgreementRule lastCase

theorem clash_of_federation {s : Child} (h : stateEntity s = some .federation) (c : Holding) :
    ¬ ((∀ e, stateEntity s = some e → c = onlyThatOf e) ∧ c.republikaSrpska = true) := by
  intro ⟨h1, h2⟩
  have h' := h1 _ h
  subst h'
  exact Bool.noConfusion h2

def witness : Child :=
  { bornIn := .abroad, residence := .entity .federation, agreement := none, applicant := some .republikaSrpska }

/-- The witness in words: a couple in Sarajevo, the wife a citizen of Republika Srpska, the husband of the Federation, adopt a child born in Ukraine who lives with them. They do
not agree, and the wife reports the child in Republika Srpska. By RL it has that citizenship; by SL it has that of the entity where it lives, the Federation. -/
theorem conflict : GenuineConflict stateNorm noAgreementNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inr (Or.inr ⟨by decide, rfl⟩)⟩, clash_of_federation rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The conflict stands if the report by the RS adopter is needed in every case of st. 3. -/
theorem conflict_if_report_always_needed : GenuineConflict stateNorm (noAgreementRule allCases) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inr (Or.inr (by decide)), rfl⟩, clash_of_federation rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- St. 2: a foreign child born in the Federation whose adopters agree on the citizenship of Republika Srpska. By RL it has that; by SL that of the entity of birth. -/
theorem conflict_agreed : GenuineConflict stateNorm agreementNorm :=
  ⟨{ bornIn := .entity .federation, residence := .entity .republikaSrpska, agreement := some .republikaSrpska, applicant := some .republikaSrpska },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash_of_federation rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

theorem no_collision_of_republikaSrpska {s : Child} {b : Norm Child Holding} (h : stateEntity s = some .republikaSrpska)
    (hb : b.deontic = .duty fun _ c => c.republikaSrpska = true) : ¬ Collide stateNorm b s := by
  intro ⟨_, _, hc⟩
  rw [hb] at hc
  refine hc ⟨false, true⟩ ⟨fun e he => ?_, rfl⟩
  cases Option.some.inj (h.symm.trans he)
  rfl

/-- Control: for a child born abroad the two laws give the same where the adopters agree on Republika Srpska. -/
theorem no_collision_abroad_agreed (s : Child) (hb : s.bornIn = .abroad) (ha : s.agreement = some .republikaSrpska) :
    ¬ Collide stateNorm agreementNorm s :=
  no_collision_of_republikaSrpska (by simp [stateEntity, hb, ha]) rfl

/-- Control: and where they do not agree, the child has no residence in BiH and the citizen of Republika Srpska applied. -/
theorem no_collision_abroad_no_residence (s : Child) (hb : s.bornIn = .abroad) (ha : s.agreement = none) (hr : s.residence = .abroad)
    (hp : s.applicant = some .republikaSrpska) : ¬ Collide stateNorm noAgreementNorm s :=
  no_collision_of_republikaSrpska (by simp [stateEntity, hb, ha, hr, hp]) rfl

/-- Control, the reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) :
    ¬ Collide (stateRule atLeastThatOf) agreementNorm s ∧ ¬ Collide (stateRule atLeastThatOf) noAgreementNorm s :=
  ⟨fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, rfl⟩,
    fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, rfl⟩⟩

end BihLaw.Findings.Bih3127
