import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2887: a legal person that breaks the rules on lending weapons: 1.000–5.000 KM (ŽZH Zakon o oružju i streljivu čl. 81 st. 1 tač. b) vs 500–4.000 KM (čl. 82 st. 1 tač. m)

Formalized in MH-2039.

**The law**: Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21. Čl. 45, 81 and 82 stand as in 5/17; no amendment touched them.
* čl. 81 st. 1: 'Novčanom kaznom u iznosu od 1.000,00 KM do 5.000,00 KM kaznit će se pravna osoba za prekršaj: … b) ako postupi suprotno odredbama članka 45. ovoga Zakona,'
* čl. 82 st. 1: 'Novčanom kaznom od 500,00 KM do 4.000,00 KM kaznit će se za prekršaj pravna osoba ako: … m) postupi protivno odredbama članka 45.'
* čl. 45 (lending): quoted at `Breach45`.
* FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 2 st. 1, 12 st. 3, 19, 22 st. 4, 24 st. 1.

**How the words are read.**
* 'Suprotno' and 'protivno' mean the same; čl. 82 st. 1 itself uses both (tač. m, nj). The two items have the same offender, the same act and the same article, so their conditions are the same and
  neither is the special one.
* One misdemeanour, described twice: the breach of one rule by one act of one person (ZP čl. 2 st. 1), fined twice by one law. An inference; `no_collision_if_two` shows the other reading.
* A range allows the court every amount in it and forbids every other. Read as two duties only, 1.000 to 4.000 KM honours both (`shared_range`).
* Mitigation (ZP čl. 19) lowers a minimum, for a legal person down to 500 KM (čl. 22 st. 4), and never lifts a ceiling: the witness fine is above the lower ceiling.

**Reading not taken.** Čl. 81 st. 3 has ammunition confiscated, so its items might be meant for ammunition only. Then tač. b would be the narrower rule for lending with ammunition and its fine would prevail
(`settled_if_ammunition_only`). The item does not say so. Čl. 45 st. 1 to 3 speak of weapons alone, and čl. 81 st. 1 tač. c fines breaches of čl. 73 st. 5, the report on weapons sold, so the article is not one on ammunition only.
-/

namespace BihLaw.Findings.Bih2887

inductive Weapon where
  | hunting
  | sport
  /-- 'staro oružje' (čl. 5 tač. z) -/
  | old
  | other
  deriving Repr, DecidableEq

/-- A weapon on loan, and what the offender did. -/
structure Lending where
  /-- The offender is a legal person. -/
  legalPerson : Bool
  /-- The offender lent the weapon (otherwise the offender borrowed it). -/
  lender : Bool
  weapon : Weapon
  /-- Ammunition was lent with it. -/
  withAmmunition : Bool
  /-- The borrower has a weapon licence or an approval to acquire that kind, or an approval to collect old weapons. -/
  borrowerHasDocument : Bool
  /-- The lender is a sports shooting organisation and the borrower its member. -/
  sportsClubToMember : Bool
  /-- The lender manages a hunting ground and lends a hunting weapon for shooting game. -/
  huntingGround : Bool
  /-- The borrower is a member of a domestic or foreign hunting organisation. -/
  borrowerHunter : Bool
  days : Nat
  /-- Only for hunting in the given ground. -/
  onlyThatGround : Bool
  /-- The police administration was notified at once, at the latest within 48 hours. -/
  notified : Bool
  /-- A certificate for carrying was issued to the borrower. -/
  certificate : Bool
  /-- The lender keeps a record of the certificates. -/
  recordKept : Bool
  /-- The borrower took the weapon out of the hunting ground. -/
  takenOut : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article }

/-- Acting contrary to čl. 45:
* st. 1 'Posuđivati se smije samo oružje za lov i sport te staro oružje.'
* st. 2 'Oružje se smije posuđivati samo osobama koje imaju oružni list za takvu vrstu oružja ili odobrenje za nabavu takve vrste oružja ili odobrenje za sakupljanje starog oružja.'
* st. 3 'Sportska streljačka organizacija koja posuđuje oružje svojim članovima mora im za nošenje takvog oružja i pripadajućeg streljiva izdati potvrdu.'
* st. 4 'Organizacija koja gospodari lovištem može, radi odstrela divljači, članovima domaćih i inozemnih lovačkih organizacija dati na poslugu lovačko oružje i streljivo najduže osam dana i to samo
  za lov u određenom lovištu, o čemu je obvezna odmah, a najkasnije u roku od 48 sati obavijestiti Policijsku upravu prema mjestu sjedišta.'
* st. 5 'Za oružje i streljivo izdano na poslugu u smislu stavka (4) ovoga članka organizacija koja gospodari lovištem izdaje potvrdu za nošenje oružja i streljiva, o čemu vodi evidenciju.'
* st. 6 'Osoba kojoj je dano oružje i streljivo na poslugu ne smije iznositi oružje i streljivo izvan lovišta kojim gospodari organizacija iz stavka (4) ovoga članka.' -/
def Breach45 (s : Lending) : Prop :=
  (s.lender = true ∧
    (s.weapon = .other ∨ s.borrowerHasDocument = false ∨ (s.sportsClubToMember = true ∧ s.certificate = false) ∨
      (s.huntingGround = true ∧
        (s.borrowerHunter = false ∨ 8 < s.days ∨ s.onlyThatGround = false ∨ s.notified = false ∨ s.certificate = false ∨ s.recordKept = false)))) ∨
  (s.lender = false ∧ s.huntingGround = true ∧ s.takenOut = true)

/-- čl. 81 st. 1 tač. b (quoted above). Conditions: a legal person; an act contrary to čl. 45. Allowed: 1.000 to 5.000 KM. -/
def heavier : Norm Lending FineKM :=
  { source := src "čl. 81 st. 1 tač. b"
    enacted := 20170418
    scope := fun s => s.legalPerson = true ∧ Breach45 s
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- čl. 82 st. 1 tač. m (quoted above). Conditions: a legal person; an act contrary to čl. 45. Compliant: 500 to 4.000 KM (500 KM is also the least a mitigated fine may be). -/
def lighter : Norm Lending FineKM :=
  { source := src "čl. 82 st. 1 tač. m"
    enacted := 20170418
    scope := fun s => s.legalPerson = true ∧ Breach45 s
    deontic := .duty fun _ c => 500 ≤ c ∧ c ≤ 4000 }

/-- An organisation that manages a hunting ground lends a rifle to a visiting hunter with a licence for five days, for its own ground, with a certificate and a record, and does not notify the police. -/
def notNotified : Lending :=
  { legalPerson := true, lender := true, weapon := .hunting, withAmmunition := false, borrowerHasDocument := true, sportsClubToMember := false, huntingGround := true,
    borrowerHunter := true, days := 5, onlyThatGround := true, notified := false, certificate := true, recordKept := true, takenOut := false }

theorem in_scope : notNotified.legalPerson = true ∧ Breach45 notNotified := by simp [Breach45, notNotified]

/-- The witness in words: the organisation above is a legal person that acted contrary to čl. 45 st. 4, so it falls under both items. Čl. 81 allows a fine of 4.500 KM; čl. 82 forbids every fine above
4.000 KM. The items have the same conditions and stand in one act without a clause between them, so no rule orders them. -/
theorem conflict : GenuineConflict heavier lighter :=
  ⟨notNotified,
    ⟨Norm.applies_of_no_exceptions rfl in_scope, Norm.applies_of_no_exceptions rfl in_scope,
      4500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Read as duties only, the two ranges share the amounts from 1.000 to 4.000 KM. -/
theorem shared_range (c : Nat) : ((1000 ≤ c ∧ c ≤ 5000) ∧ (500 ≤ c ∧ c ≤ 4000)) ↔ (1000 ≤ c ∧ c ≤ 4000) := by omega

/-- čl. 81 st. 1 tač. b if it reached only loans with ammunition. -/
def heavierAmmunitionOnly : Norm Lending FineKM :=
  { heavier with scope := fun s => heavier.scope s ∧ s.withAmmunition = true }

theorem settled_if_ammunition_only : Settled heavierAmmunitionOnly lighter :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, notNotified, in_scope, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  underArt81 : FineKM
  underArt82 : FineKM
  deriving Repr, DecidableEq

def heavierIfTwo : Norm Lending Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun _ f => 1000 ≤ f.underArt81 ∧ f.underArt81 ≤ 5000 }

def lighterIfTwo : Norm Lending Fixings :=
  { source := lighter.source, scope := lighter.scope, deontic := .duty fun _ f => 500 ≤ f.underArt82 ∧ f.underArt82 ≤ 4000 }

theorem no_collision_if_two (s : Lending) : ¬ Collide heavierIfTwo lighterIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨4500, 2000⟩ ⟨⟨by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih2887
