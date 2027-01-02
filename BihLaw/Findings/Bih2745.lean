import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2745 (rejected): water act for an environmental permit: the ministry applies for it (water law čl. 112 st. 2) vs the applicant attaches it or the application is dismissed (environment law čl. 86 st. 3 tač. j, 87 st. 2)

**ZV**: FBiH Zakon o vodama (70/06). **ZZO**: FBiH Zakon o zaštiti okoliša (15/21). Neither was amended. Formalized in MH-1976.

The provisions.
* ZV čl. 112 st. 1, 2: 'Okolinska dozvola … izdaje se na osnovu prethodne vodne saglasnosti za objekte za koje je ovim Zakonom propisana obaveza pribavljanja prethodne vodne saglasnosti.' 'Zahtjev za izdavanje prethodne vodne
  saglasnosti iz stava 1. ovog člana podnosi organ nadležan za izdavanje okolinske dozvole.' Čl. 111 st. 2: it 'pribavlja se u postupku izdavanja okolinske dozvole'.
* ZV čl. 120 st. 1: a water act is issued 'na pisani zahtjev investitora, odnosno korisnika, … organa nadležnog za izdavanje okolinske dozvole …'.
* ZZO čl. 86 st. 3 tač. j: 'pravomoćni vodni akt' is attached to the application; čl. 4: that is 'prethodnu vodnu saglasnost ili vodnu saglasnost ili vodnu dozvolu u skladu sa Zakonom o vodama'.
* ZZO čl. 87 st. 1, 2: the ministry asks the applicant for what is missing; 'Ako podnosiocj zahtjeva ne dostavi tražene podatke ili dokumentaciju u određenom roku, nadležno ministarstvo će bez odgađanja donijeti zaključak o
  odbacivanju zahtjeva.'
* ZZO čl. 147: 'Odredbe posebnih zakona i provedbenih propisa kojima se uređuju pitanja zaštite okoliša koji nisu u suprotnosti sa ovim zakonom nastavljaju se primjenjivati.'

**The environment law prevails**, for two reasons, each enough where it applies.
* *Posterior* (`settled_by_date`): as written the conditions cross. Čl. 112 speaks also before the time limit has passed; čl. 86 and 87 speak also of an existing plant that lacks its water permit, for which čl. 112 has no rule.
  Neither is narrower, and ZZO is of 2021, ZV of 2006.
* Čl. 147 (`not_genuine`, `not_genuine_at_deadline`): special laws on environmental matters go on applying where they are not contrary to ZZO, so a contrary provision does not. ZZO itself counts the water law among them: čl. 12
  st. 3, čl. 14 st. 5 ('Zaštita voda definisana je posebnim propisom koji reguliše oblast voda'). This matters when čl. 112 is compared only at the moment of dismissal: there it is the narrower and earlier rule, and without the
  clause the conflict would be genuine (`conflict_without_clause`).
Both are inferences: čl. 147 says what goes on applying, not in words what stops. It is read as čl. 58 of the state pay law was (BIH-2516, 2517).

What is left of čl. 112: a preliminary consent is still the basis of the permit (st. 1) and ZV čl. 120 st. 1 lets the investor apply for it, so the applicant can do what ZZO asks.

The duty of čl. 112 is read as applying for the consent and keeping the case open until it is there. If it were only to send the request, the ministry could do that and still dismiss (`no_collision_if_only_request`).
-/

namespace BihLaw.Findings.Bih2745

/-- An application for an environmental permit, at one moment of the procedure. -/
structure Application where
  /-- The plant needs an environmental permit (ZZO čl. 83). -/
  permitNeeded : Bool
  /-- ZV prescribes a preliminary water consent for it (čl. 109, 111). False for an existing plant that needs only its water permit. -/
  consentPrescribed : Bool
  /-- A final water act of the kind the plant needs is attached. -/
  waterActAttached : Bool
  /-- The ministry asked the applicant for it and the time it set has passed (ZZO čl. 87 st. 1, 2). -/
  timePassed : Bool
  deriving DecidableEq, Repr

/-- What the ministry does. -/
structure Step where
  requestsConsent : Bool
  dismisses : Bool
  deriving DecidableEq, Repr

def zv (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama", gazette := "Službene novine Federacije BiH 70/06", article }

def zzo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- ZV čl. 111 st. 2, 112 st. 1, 2, their own words. Conditions: a plant that needs both acts, no water act yet. The ministry applies for the consent and obtains it in the procedure, so it does not dismiss.
In force on the eighth day after 20 November 2006 (čl. 224). -/
def ministryAppliesAlone : Norm Application Step :=
  { source := zv "čl. 111 st. 2, čl. 112 st. 1, 2"
    enacted := 20061128
    scope := fun s => s.permitNeeded = true ∧ s.consentPrescribed = true ∧ s.waterActAttached = false
    deontic := .duty fun _ c => c.requestsConsent = true ∧ c.dismisses = false }

/-- ZZO čl. 86 st. 3 tač. j, čl. 87 st. 2, for a missing water act. In force on the eighth day after 24 February 2021 (čl. 149). -/
def dismissal : Norm Application Step :=
  { source := zzo "čl. 86 st. 3 tač. j, čl. 87 st. 2"
    enacted := 20210304
    scope := fun s => s.permitNeeded = true ∧ s.waterActAttached = false ∧ s.timePassed = true
    deontic := .duty fun _ c => c.dismisses = true }

/-- ZZO čl. 147, quoted above: a provision of a special law does not apply where it is contrary to ZZO, that is where ZZO orders the dismissal. -/
def clause147 : Exception Application :=
  { source := zzo "čl. 147", holds := fun s => s.waterActAttached = false ∧ s.timePassed = true }

/-- ZV čl. 112 as it applies beside ZZO. -/
def ministryApplies : Norm Application Step := { ministryAppliesAlone with exceptions := [clause147] }

/-- A new factory on a river; the investor leaves the consent to the ministry and the time for supplying it has passed. -/
def factory : Application := { permitNeeded := true, consentPrescribed := true, waterActAttached := false, timePassed := true }

/-- Without čl. 147 the two duties collide. -/
theorem collide : Collide ministryAppliesAlone dismissal factory :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.symm.trans h2)⟩

/-- **BIH-2745 is no genuine conflict**: wherever ZZO orders the dismissal, its čl. 147 stops čl. 112 of ZV. -/
theorem not_genuine : ¬ GenuineConflict ministryApplies dismissal :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨clause147, List.mem_singleton.mpr rfl, h.1.2.1.1.2⟩) h

/-- Čl. 112 is not the narrower rule: it speaks also before the time has passed. -/
theorem water_not_narrower : ¬ MoreSpecific ministryAppliesAlone dismissal :=
  fun h => Bool.noConfusion (h.1 { factory with timePassed := false } ⟨rfl, rfl, rfl⟩).2.2

/-- Nor is the dismissal: it reaches an existing plant without its water permit. -/
theorem dismissal_not_narrower : ¬ MoreSpecific dismissal ministryAppliesAlone :=
  fun h => Bool.noConfusion (h.1 { factory with consentPrescribed := false } ⟨rfl, rfl, rfl⟩).2.1

/-- **Also without čl. 147 the later law prevails**, since the conditions cross. -/
theorem settled_by_date : Settled dismissal ministryAppliesAlone := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact water_not_narrower h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Čl. 112 compared only at the moment when the time has passed. -/
def atDeadlineAlone : Norm Application Step :=
  { ministryAppliesAlone with scope := fun s => ministryAppliesAlone.scope s ∧ s.timePassed = true }

/-- Control, the reading not taken: so compared, and without čl. 147, the water law is special and earlier, the environment law general and later. -/
theorem conflict_without_clause : GenuineConflict atDeadlineAlone dismissal :=
  ⟨factory, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩, collide.2.1, collide.2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.1.1, h.1.2.2, h.2⟩, { factory with consentPrescribed := false }, ⟨rfl, rfl, rfl⟩,
        fun h => Bool.noConfusion h.1.2.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- With čl. 147 that comparison is no genuine conflict either. -/
theorem not_genuine_at_deadline : ¬ GenuineConflict { atDeadlineAlone with exceptions := [clause147] } dismissal :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨clause147, List.mem_singleton.mpr rfl, h.1.2.1.1.2⟩) h

/-- Čl. 112 st. 2 read as no more than sending the request. -/
def onlyRequest : Norm Application Step := { ministryAppliesAlone with deontic := .duty fun _ c => c.requestsConsent = true }

/-- Control: on that reading the ministry can do both. -/
theorem no_collision_if_only_request (s : Application) : ¬ Collide onlyRequest dismissal s :=
  fun h => h.2.2 { requestsConsent := true, dismisses := true } ⟨rfl, rfl⟩

/-- An investor who obtained the consent first (ZV čl. 120 st. 1) keeps both laws. -/
theorem no_collision_if_attached (s : Application) (h : s.waterActAttached = true) : ¬ Collide ministryAppliesAlone dismissal s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2)

end BihLaw.Findings.Bih2745
