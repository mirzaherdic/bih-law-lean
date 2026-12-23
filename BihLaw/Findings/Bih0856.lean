import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0856 (rejected): special service of the 1991–1995 defence in single duration counted in the insurance service of a Kanton Sarajevo police officer (KS Zakon o policijskim službenicima čl. 123) vs special service is not insurance service (FBiH Zakon o penzijskom i invalidskom osiguranju čl. 37)

Formalized in MH-825; the Kanton Sarajevo counterpart of BIH-0689 (Tuzlanski), BIH-0714 (Zeničko-dobojski), BIH-0745
(Bosansko-podrinjski), BIH-0763 (Srednjobosanski) and BIH-0808 (Zapadnohercegovački), decided the same way.

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26), čl. 123
(text of 38/18, not amended): 'Poseban staž iz Zakona o penzijskom i invalidskom osiguranju u jednostrukom trajanju
uračunava se u staž osiguranja za policijskog službenika iz člana 122 stav (1) ovog zakona, samo uz pismenu saglasnost lica
na kojeg se ta saglasnost odnosi.' čl. 122 st. 1: an officer defined by čl. 2 of the federal pension law, with at least 15
uninterrupted years of insurance service as a police officer, and that status when the right is acquired.

Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26),
čl. 36 st. 1: the time of the defence counts 'u penzijski staž, kao poseban staž u dvostrukom trajanju'. čl. 37: 'Poseban
staž iz člana 36. ovog zakona, ne čini staž osiguranja, bez obzira na to da li je unesen u matičnu evidenciju nosioca
osiguranja.' čl. 38 st. 1: it is counted in pension service only with the person's written consent. čl. 40: an old-age
pension 'kada navrši 40 godina staža osiguranja bez obzira na godine života'.

**What čl. 123 counts.** Insurance service, as it says; 'staž osiguranja' is not a slip for 'penzijski staž'. The federal
law already counts the time twice in pension service, so a rule counting it once there would only take from the officer,
and nobody would consent to it. Counted once in insurance service it gives him something the general rule does not. The
federal legislature wrote the same sentence in the same gazette issue as the pension law: Zakon o policijskim
službenicima Federacije Bosne i Hercegovine čl. 104b, inserted by 13/18. The act itself keeps the two terms apart (čl. 118
st. 1 tač. d: 'najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža'). So the two norms collide
(`collide`).

**Why the finding is rejected.** The federal pension law refers the police officer's pension rights to his special law.
Čl. 2 tač. k: 'Policijski službenik, u smislu ovog zakona, je lice koje je kao takvo definisano posebnim zakonom **na
osnovu kojeg prava iz penzijskog i invalidskog osiguranja ostvaruje kod nosioca osiguranja**, kao i posebnim zakonom Bosne
i Hercegovine, a koje ima prebivalište na teritoriji Federacije Bosne i Hercegovine'. This is read as an express clause giving way to that law, for the reasons set out in
`BihLaw/Findings/Bih0855.lean`: the words themselves, a definition that otherwise does nothing in the act, its use by
federal čl. 104a and 104b of the same day, čl. 129 st. 1 tač. a, and the cantons' own police forces. Čl. 37 was published
together with federal čl. 104b and has no words against it: 'bez obzira na to' concerns only the entry in the insurer's
records.

What the rejection rests on is shown: without the clause the pair would be genuine (`genuine_without_clause`).

Modelling choices.
* Service is in whole years. Conduct: the years of insurance service the Federal Institute establishes.
* 'uračunava se' is read as a duty of the Institute once the officer has consented in writing.
* A final conviction for a war crime excludes special service altogether (čl. 38 st. 2): such an officer has none
  (`defenceYears` is recognised special service).
* The definition of čl. 2 tač. k, taken over by čl. 122 st. 1, requires residence in the Federation (`resident`).
-/

namespace BihLaw.Findings.Bih0856

/-- An insured person whose insurance service the Federal Institute establishes. -/
structure Insured where
  /-- A police officer of the Police Administration of the Ministry of Internal Affairs of Kanton Sarajevo (KS čl. 2). -/
  ksOfficer : Bool
  /-- He resides on the territory of the Federation (ZPIO čl. 2 tač. k, to which KS čl. 122 st. 1 refers). -/
  resident : Bool
  /-- Uninterrupted years of insurance service as a police officer (KS čl. 122 st. 1 tač. a). -/
  policeYears : Nat
  /-- He is a police officer when he acquires the right (tač. b). -/
  officerAtPension : Bool
  /-- Written consent to the counting of the special service (KS čl. 123; ZPIO čl. 38 st. 1). -/
  consent : Bool
  /-- Years of insurance service without the special service. -/
  insuranceYears : Nat
  /-- Recognised years spent in the defence of BiH, in single duration (ZPIO čl. 36). -/
  defenceYears : Nat
  deriving Repr

def ksAct : String := "Zakon o policijskim službenicima Kantona Sarajevo"

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := ksAct,
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26",
    article := "čl. 123" }

def zpioSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
    article := "čl. 37" }

/-- KS čl. 123 (quoted above). Conditions encoded: the officer of čl. 122 st. 1 (resident in the Federation, ZPIO
čl. 2 tač. k), with special service, who consented in writing. Compliant: the special service is added once to the
insurance service. -/
def countedOnce : Norm Insured Nat :=
  { source := ksSource
    scope := fun s => s.ksOfficer = true ∧ s.resident = true ∧ 15 ≤ s.policeYears ∧ s.officerAtPension = true ∧
      0 < s.defenceYears ∧ s.consent = true
    deontic := .duty fun s c => c = s.insuranceYears + s.defenceYears }

/-- ZPIO čl. 37 (quoted above). Conditions encoded: a person with special service. Compliant: the insurance service is
established without it.

`yields`: čl. 2 tač. k, 'lice koje je kao takvo definisano posebnim zakonom na osnovu kojeg prava iz penzijskog i
invalidskog osiguranja ostvaruje kod nosioca osiguranja': to the law that defines the police officer. -/
def notInsurance : Norm Insured Nat :=
  { source := zpioSource
    scope := fun s => 0 < s.defenceYears
    yields := fun src => src.rank = .law ∧ src.act = ksAct
    deontic := .duty fun s c => c = s.insuranceYears }

/-- An officer aged 55 with 36 years of insurance service and four years in the defence of BiH, who has consented. -/
def witness : Insured :=
  { ksOfficer := true, resident := true, policeYears := 30, officerAtPension := true, consent := true,
    insuranceYears := 36, defenceYears := 4 }

/-- Both norms cover the witness: 40 years of insurance service under the cantonal law (enough for a pension at any age,
ZPIO čl. 40), 36 under federal čl. 37. -/
theorem collide : Collide countedOnce notInsurance witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show 0 < 4 by decide),
    fun c ⟨h1, h2⟩ => by
      have h1' : c = 40 := h1
      have h2' : c = 36 := h2
      omega⟩

/-- The federal law gives way to the officer's special law on his pension rights (čl. 2 tač. k), and no rule points the
other way. -/
theorem settled : Settled countedOnce notInsurance := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, countedOnce, notInsurance, ksSource, zpioSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, countedOnce, notInsurance, ksSource, zpioSource])
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, countedOnce, notInsurance, ksSource, zpioSource])
    · exact absurd h (by simp [notInsurance, zpioSource])
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- So no situation is a genuine conflict between them: the rejection of BIH-0856. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt countedOnce notInsurance s :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-- What the rejection rests on: if čl. 2 tač. k gave way to nothing, the collision would be genuine. -/
theorem genuine_without_clause :
    GenuineConflict countedOnce { notInsurance with yields := fun _ => False } :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0856
