import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0681, cross-check (MH-1107)

Second formalization, written without reading `BihLaw.Findings.Bih0681` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1107 and the text in `corpus/`.

**Tuzlanski kanton**, Закон о здравственој заштити (12/25, 2/26), čl. 62 st. 4: "Директора здравствене установе чији је
оснивач ЈЛС именује управни одбор здравствене установе, уз претходну сагласност градоначелника/начелника. Уколико
начелник/градоначелник не достави сагласност управном одбору у року од 30 дана од дана тражења сагласности, сагласност
даје општинско/градско вијеће."

**FBiH**, Zakon o zdravstvenoj zaštiti (46/10, 75/13), čl. 66 st. 5: "Direktora zdravstvene ustanove čiji je osnivač
opština, imenuje upravni odbor zdravstvene ustanove, uz prethodnu saglasnost opštinskog načelnika."

**Readings.**
* The cantonal norm is a permission to the board: with the council's consent it may appoint. The federal norm makes the
  municipal head's prior consent a condition of every appointment: a prohibition of appointing without it.
* "не достави сагласност" covers silence and a refusal alike; the witness is silence, the undisputed case.
* 'opština' is read literally; the witness is a municipality.
* Both laws require a public advertisement (TK čl. 62 st. 1, FBiH čl. 66 st. 1) and a candidate meeting the listed
  conditions (TK st. 5, FBiH st. 6). They are conditions of the permission.
* An acting director (TK čl. 63, FBiH čl. 67) is appointed without consent under both laws, but that is another office.
* TK čl. 222 (until the network of health activity is adopted, institutions continue "по ранијим прописима") is encoded
  as an exception, on its broad reading; the witness lies after the adoption.
* FBiH čl. 53 st. 7 lets cantons regulate only the founding of institutions more closely.
-/

namespace BihLaw.Findings.Bih0681CrossCheck

open BihLaw

inductive Founder where
  /-- "opština" -/
  | municipality
  /-- "grad" -/
  | city
  | canton
  | federationAloneOrJointly
  | privatePerson
  deriving DecidableEq, Repr

/-- The governing board is about to appoint a director. -/
structure Situation where
  founder : Founder
  /-- the institution is in Tuzlanski kanton (TK čl. 1) -/
  inTuzlaCanton : Bool
  /-- "на основу јавног огласа" -/
  advertised : Bool
  /-- the candidate meets the conditions for a director -/
  qualified : Bool
  /-- days since "дан тражења сагласности" -/
  daysSinceConsentSought : Nat
  /-- the municipal head or mayor gave consent within the 30 days -/
  consentedInTime : Bool
  /-- the municipal head's or mayor's consent exists before the appointment, in time or late -/
  headConsent : Bool
  /-- the municipal or city council has given its consent -/
  councilConsent : Bool
  /-- the network of health activity has been adopted (TK čl. 222) -/
  networkAdopted : Bool
  deriving DecidableEq, Repr

/-- What the board does. -/
inductive Conduct where
  | appoint
  | refrain
  deriving DecidableEq, Repr

def tkLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о здравственој заштити Тузланског кантона"
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- TK čl. 222, on its broad reading. -/
def untilNetwork : Exception Situation :=
  { source := tkLaw "čl. 222", holds := fun s => s.networkAdopted = false }

/-- TK čl. 62 st. 4, second sentence, with st. 1 and 5: founded by a local self-government unit, no consent of its head
within 30 days of the request, the council consented. The board may appoint. -/
def mayAppointOnCouncilsConsent : Norm Situation Conduct :=
  { source := tkLaw "čl. 62 st. 4"
    enacted := 20250821
    scope := fun s => s.inTuzlaCanton = true ∧ (s.founder = .municipality ∨ s.founder = .city) ∧
      s.advertised = true ∧ s.qualified = true ∧ 30 < s.daysSinceConsentSought ∧ s.consentedInTime = false ∧
      s.councilConsent = true
    exceptions := [untilNetwork]
    deontic := .permission fun _ c => c = .appoint }

/-- FBiH čl. 66 st. 5: founded by a municipality. An appointment needs the municipal head's prior consent. -/
def onlyWithHeadsConsent : Norm Situation Conduct :=
  { source := fbihLaw "čl. 66 st. 5"
    enacted := 20100810
    scope := fun s => s.founder = .municipality
    deontic := .duty fun s c => c = .appoint → s.headConsent = true }

/-- A municipal health centre in Tuzlanski kanton; the board asked for consent to a qualified, advertised candidate 31
days ago, the municipal head has not answered, and the municipal council has consented. -/
def witness : Situation :=
  { founder := .municipality, inTuzlaCanton := true, advertised := true, qualified := true
    daysSinceConsentSought := 31, consentedInTime := false, headConsent := false, councilConsent := true
    networkAdopted := true }

theorem collide : Collide mayAppointOnCouncilsConsent onlyWithHeadsConsent witness := by
  refine ⟨⟨by simp [mayAppointOnCouncilsConsent, witness], ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp [mayAppointOnCouncilsConsent] at he
    subst he
    simp [untilNetwork, witness]
  · exact ⟨.appoint, rfl, fun h => absurd (h rfl) (by decide)⟩

/-- In the witness the cantonal law lets the board appoint on the council's consent; the federal law forbids it, since
the municipal head has not consented. Two legal orders, no yielding clause. -/
theorem conflict : GenuineConflict mayAppointOnCouncilsConsent onlyWithHeadsConsent :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [mayAppointOnCouncilsConsent, onlyWithHeadsConsent, tkLaw, fbihLaw])
      (fun h => h) (fun h => h)⟩

/-- Control: with the head's consent, though late, nothing collides. -/
theorem compatible_with_heads_consent (s : Situation) (h : s.headConsent = true) :
    ¬ Collide mayAppointOnCouncilsConsent onlyWithHeadsConsent s := by
  intro hc
  obtain ⟨_, _, hn⟩ := hc.2.2
  exact hn fun _ => h

/-- Control: on the 30th day the council cannot step in yet. -/
theorem no_collide_day_30 :
    ¬ Collide mayAppointOnCouncilsConsent onlyWithHeadsConsent { witness with daysSinceConsentSought := 30 } :=
  fun hc => absurd hc.1.1.2.2.2.2.1 (Nat.lt_irrefl 30)

end BihLaw.Findings.Bih0681CrossCheck
