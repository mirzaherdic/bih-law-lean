import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0021: appeals in matters under entity substantive law decided by the body that law names (čl. 210 st. 4, added by 23/19) vs by the Appeal Commission (čl. 11 st. 1, čl. 210 st. 1)

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00, …, 48/11 prečišćeni tekst, 21/18, 23/19). Rejected candidate, proved here (MH-272).

An appeal against a first-instance decision of a body of the administration (or an institution with
public powers) in a matter decided under an entity's substantive law: čl. 11 st. 1 and čl. 210 st.
1 give it to the Appeal Commission, čl. 210 st. 4 to the body the substantive law names. Where that
body is not the Commission they collide (`collide`).

* Against čl. 210 st. 1, st. 4 is an exception written in the text ('Izuzetno od stava 1 ovog
  člana'): st. 1 carries it in `exceptions`, is defeated wherever st. 4 applies, and the two never
  conflict (`not_genuine_210`).
* Against čl. 11 st. 1 the 'Izuzetno' says nothing (it names only st. 1 of čl. 210), but st. 4 is
  strictly narrower (first-instance acts of bodies of the administration and institutions with
  public powers, entity substantive law applied) in the same act, so *lex specialis* settles the
  collision for st. 4 (`settled`, the theorem the finding names; `settled_210` likewise against
  čl. 210 st. 1, written without its exception).

That st. 4 was added by 23/19 counts for nothing in Lean: provisions of one consolidated act are
never ordered by *lex posterior* (`docs/method.md`).

Modelling choices. The situation type is an appeal lodged against a first-instance rješenje: čl.
11 st. 1 speaks of rješenja only, čl. 210 st. 1 and 4 also of 'drugi pojedinačni upravni akti';
restricting both alike in the type keeps st. 4 from looking broader than čl. 11 for acts čl. 11
does not govern. čl. 11 st. 1 is read for every first-instance rješenje, as written; the
first-instance bodies outside čl. 210 st. 1 (`Body.other`, e.g. the Mayor, against whom čl. 209
st. 3 allows no appeal) only make it broader.
-/

namespace BihLaw.Findings.Bih0021

/-- The body that decided at first instance. -/
inductive Body where
  /-- 'organi uprave' (bodies of the administration of the District). -/
  | administration
  /-- 'institucije s javnim ovlašćenjima' -/
  | publicPowers
  /-- Any other first-instance body. -/
  | other
  deriving Repr, DecidableEq

/-- Who decides the appeal. -/
inductive Decider where
  /-- 'Apelaciona komisija' -/
  | appealCommission
  /-- Another body. -/
  | otherBody
  deriving Repr, DecidableEq

/-- An appeal against a first-instance rješenje. -/
structure Appeal where
  body : Body
  /-- The matter was decided applying an entity's substantive law ('ukoliko se radi o primjeni
  materijalnih propisa entiteta'). -/
  entityLaw : Bool
  /-- The body to which that substantive law refers appeals ('onaj organ na koji upućuje
  materijalni propis'). -/
  namedBody : Decider
  deriving Repr

/-- 'organi uprave i institucije s javnim ovlašćenjima' (čl. 210 st. 1 and 4). -/
def adminOrPublic : Body → Bool
  | .administration => true
  | .publicPowers => true
  | .other => false

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 11 st. 1: "Stranka ima pravo žalbe protiv prvostepenog rješenja Apelacionoj komisiji."

Conditions encoded: an appeal against a first-instance rješenje (every `Appeal`). Compliant: the
Appeal Commission decides it. -/
def principleArt11 : Norm Appeal Decider :=
  { source := source "čl. 11 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ d => d = .appealCommission }

/-- čl. 210 st. 1: "O žalbi protiv rješenja i drugih pojedinačnih upravnih akata, koje u prvom
stepenu donose organi uprave i institucije s javnim ovlašćenjima, rješava Apelaciona komisija."

Conditions encoded: the first-instance body is a body of the administration or an institution with
public powers. Compliant: the Appeal Commission decides. Written without its exception, for the
*lex specialis* comparison. -/
def commission210 : Norm Appeal Decider :=
  { source := source "čl. 210 st. 1"
    scope := fun s => adminOrPublic s.body = true
    deontic := .duty fun _ d => d = .appealCommission }

/-- čl. 210 st. 4 as an exception to st. 1: "Izuzetno od stava 1 ovog člana, … ukoliko se radi o
primjeni materijalnih propisa entiteta." -/
def entityLawException : Exception Appeal :=
  { source := source "čl. 210 st. 4", holds := fun s => s.entityLaw = true }

/-- čl. 210 st. 1 with the exception st. 4 writes into it. -/
def commission210WithException : Norm Appeal Decider :=
  { commission210 with exceptions := [entityLawException] }

/-- čl. 210 st. 4 (added by 23/19): "Izuzetno od stava 1 ovog člana, o žalbi protiv rješenja i
drugih pojedinačnih upravnih akata, koje u prvom stepenu donose organi uprave i institucije s
javnim ovlašćenjima, rješava onaj organ na koji upućuje materijalni propis, ukoliko se radi o
primjeni materijalnih propisa entiteta."

Conditions encoded: the first-instance body is a body of the administration or an institution with
public powers, and the matter was decided applying an entity's substantive law. Compliant: the body
that substantive law names decides. -/
def entityLawAppeal : Norm Appeal Decider :=
  { source := source "čl. 210 st. 4"
    scope := fun s => adminOrPublic s.body = true ∧ s.entityLaw = true
    deontic := .duty fun s d => d = s.namedBody }

/-- Witness: a decision of a body of the administration under an entity's substantive law, which
sends appeals to a body other than the Commission. čl. 11 st. 1 gives the appeal to the
Commission, čl. 210 st. 4 to that body. -/
theorem collide : Collide entityLawAppeal principleArt11 ⟨.administration, true, .otherBody⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun d h => by
      have h₁ : d = .otherBody := h.1
      have h₂ : d = .appealCommission := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- čl. 210 st. 4 is strictly narrower than čl. 11 st. 1: a decision not under entity law falls
under čl. 11 only. -/
theorem more_specific : MoreSpecific entityLawAppeal principleArt11 :=
  ⟨fun _ _ => trivial, ⟨⟨.administration, false, .appealCommission⟩, trivial,
    fun h => Bool.false_ne_true h.2⟩⟩

/-- Same act, rank and legal order, čl. 210 st. 4 strictly narrower, no clause on priority between
it and čl. 11: *lex specialis* settles the collision for st. 4. The rejection of BIH-0021,
proved. -/
theorem settled : Settled entityLawAppeal principleArt11 :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt entityLawAppeal principleArt11 s :=
  fun _ => not_genuine_of_settled (.inl settled)

/-- Against čl. 210 st. 1 written without its exception, st. 4 is strictly narrower too. -/
theorem settled_210 : Settled entityLawAppeal commission210 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨.administration, false, .appealCommission⟩, rfl,
      fun h => Bool.false_ne_true h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With its exception, čl. 210 st. 1 never conflicts with st. 4: wherever st. 4 applies, the
'Izuzetno' defeats st. 1. -/
theorem not_genuine_210 : ∀ s, ¬ GenuineConflictAt entityLawAppeal commission210WithException s := by
  intro s hg
  exact not_collide_of_defeated_right ⟨entityLawException, List.Mem.head _, hg.1.1.1.2⟩ hg.1

end BihLaw.Findings.Bih0021
