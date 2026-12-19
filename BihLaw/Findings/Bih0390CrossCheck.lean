import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0390, cross-check (MH-650)

Second formalization, written without reading `BihLaw.Findings.Bih0390` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-650 and the texts in
`corpus/canton-unsko-sanski/zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 13/16, 16/17, 8/24), `corpus/fbih/ustav-federacije-bosne-i-hercegovine/` and
`corpus/fbih/odluka-kojom-se-donose-amandmani-na-ustav-federacije-bosne-i-hercegovine/` (Amendment CXXVIII,
Službene novine Federacije BiH 79/22).

**The texts.**

* USK Zakon čl. 5: "Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva
  na teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini." čl. 1: the
  Ministry is the "Ministarstvo unutrašnjih poslova Unsko-sanskog kantona"; čl. 3 st. 1: "Uprava policije je
  kantonalna uprava u sastavu Ministarstva".
* Ustav FBiH čl. V.1: "U izvršavanju svojih nadležnosti utvrđenih u članovima III. 2. i 4. svaki kanton će: … c)
  osigurati da konstitutivni narodi i pripadnici grupe Ostalih budu proporcionalno zastupljeni u ministarstvima
  kantona. Takva proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine do potpune provedbe
  Aneksa 7." čl. III.4: the cantons are competent in particular for "a) uspostavljanje i nadziranje policijskih
  snaga …".
* Ustav FBiH čl. IX.11a: "Konstitutivni narodi i grupa Ostalih će biti proporcionalno zastupljeni u javnim
  institucijama u Federaciji BiH. Kao ustavni princip, takva proporcionalna zastupljenost će se bazirati na popisu iz
  1991. godine, dok se Aneks 7. u potpunosti ne provede, u skladu sa Zakonom o državnoj službi Bosne i Hercegovine.
  … Javne institucije u smislu ovog člana su ministarstva u Vladi Federacije BiH i vladama kantona, …"
* Ustav FBiH čl. IX.7 (st. 1 since Amendment CXXVIII): "Objavljeni rezultati popisa stanovništva iz 1991. godine na
  odgovarajući način će se koristiti za sva izračunavanja koja zahtijevaju demografske podatke dok se Aneks 7. u
  potpunosti ne provede." Amendment CXXVIII adds st. 2: "Izuzetno od odredbe stava (1) ovog člana, objavljeni
  rezultati posljednjeg popisa stanovništva u Bosni i Hercegovini koristit će se za izračunavanja koja zahtijevaju
  demografske podatke a potrebna su za izbor delegata u Dom naroda."

**The model.** The situation is the staffing of the USK Ministry of Internal Affairs or of its Police
Administration, with the shares of the constituent peoples and the Others in the canton's population by the 1991
census and by the last census, and whether the period before full implementation of Annex 7 is still running ('do
potpune provedbe Aneksa 7.', an `OpenTerm`, as in `BihLaw.Collective.Composition`). The conduct is the composition
of the employees (each group's share, in per cent).

* *USK čl. 5* (`cantonalLaw`): the employees' shares are the shares by the last census.
* *Ustav FBiH čl. V.1 tač. c* (`ustavV1c`): in a cantonal ministry (the canton exercising its competence of
  čl. III.4 a), while Annex 7 is not fully implemented, the shares are those of the 1991 census. *čl. IX.11a*
  (`ustavIX11a`) says the same for the public institutions it lists, cantonal ministries among them. *čl. IX.7*
  (`ustavIX7`) says it for every calculation that needs demographic data, with the exception of Amendment CXXVIII
  (the election of delegates to the House of Peoples).

**Readings.**

* 'odražava nacionalnu strukturu stanovništva' and 'proporcionalno zastupljeni' are both read as employees' shares
  equal to the population shares. A tolerance in either would leave the collision wherever the two censuses differ
  by more than it.
* The witness is the Ministry itself, a "ministarstvo kantona"; whether the Police Administration, a cantonal
  administration within the Ministry, is a ministry in the sense of V.1 c and IX.11a is left open (the norms'
  conditions require the Ministry).
* The witness's shares are hypothetical. The collision needs the national structure of the canton by the last
  census to differ from that by the 1991 census; the census results are not in `corpus/`, so that fact is not
  checked here.
-/

namespace BihLaw.Findings.Bih0390CrossCheck

open BihLaw

/-- The constituent peoples and the group of Others. -/
inductive Group where
  | bosniaks
  | croats
  | serbs
  | others
  deriving Repr, DecidableEq

/-- The body whose employees are counted. -/
inductive Body where
  /-- the Ministry of Internal Affairs of the canton -/
  | ministry
  /-- the Police Administration, "kantonalna uprava u sastavu Ministarstva" (čl. 3 st. 1) -/
  | policeAdministration
  deriving Repr, DecidableEq

/-- The staffing of a body under the USK Zakon o unutrašnjim poslovima. -/
structure Situation where
  body : Body
  /-- each group's share of the canton's population by the 1991 census, in per cent -/
  census1991 : Group → Nat
  /-- each group's share by the last census in Bosnia and Herzegovina, in per cent -/
  lastCensus : Group → Nat
  /-- the calculation serves the election of delegates to the House of Peoples (Amendment CXXVIII) -/
  forHouseOfPeoples : Bool

/-- The composition of the employees: each group's share, in per cent. -/
structure Conduct where
  share : Group → Nat

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article }

def ustavSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08, 79/22", article }

/-- 'do potpune provedbe Aneksa 7.' (V.1 tač. c), 'dok se Aneks 7. u potpunosti ne provede' (IX.11a, IX.7): the
period before full implementation of Annex 7 is still running. -/
def annex7Pending : OpenTerm Situation :=
  { term := "do potpune provedbe Aneksa 7.", source := ustavSrc "čl. V.1 tač. c"
    decidedBy := "the Constitutional Court of the Federation, in a dispute; no body is named to declare it"
    why := "the Constitution names no act or date that marks the full implementation of Annex 7" }

/-- USK čl. 5: the composition of the employees of the Ministry and the Police Administration reflects the
national structure of the canton's population by the last census. -/
def cantonalLaw : Norm Situation Conduct :=
  { source := uskSrc "čl. 5"
    scope := fun _ => True
    deontic := .duty fun s c => ∀ g, c.share g = s.lastCensus g }

/-- Ustav FBiH čl. V.1 tač. c: in exercising its competences of III.2 and III.4 (here III.4 a, the police), the
canton ensures proportional representation in its ministries, by the 1991 census until Annex 7 is fully
implemented. Conditions: a cantonal ministry, the period before full implementation. -/
def ustavV1c : Norm Situation Conduct :=
  { source := ustavSrc "čl. V.1 tač. c"
    scope := fun s => s.body = .ministry ∧ annex7Pending.Holds s
    deontic := .duty fun s c => ∀ g, c.share g = s.census1991 g }

/-- Ustav FBiH čl. IX.11a: proportional representation in the public institutions it lists (ministries of the
cantonal governments among them), based on the 1991 census until Annex 7 is fully implemented. -/
def ustavIX11a : Norm Situation Conduct :=
  { source := ustavSrc "čl. IX.11a"
    scope := fun s => s.body = .ministry ∧ annex7Pending.Holds s
    deontic := .duty fun s c => ∀ g, c.share g = s.census1991 g }

/-- Ustav FBiH čl. IX.7 st. 1: the 1991 census for every calculation that needs demographic data until Annex 7
is fully implemented. Exception: st. 2 (Amendment CXXVIII), the election of delegates to the House of Peoples. -/
def ustavIX7 : Norm Situation Conduct :=
  { source := ustavSrc "čl. IX.7 st. 1"
    scope := fun s => annex7Pending.Holds s
    exceptions := [{ source := ustavSrc "čl. IX.7 st. 2 (Amandman CXXVIII)",
                     holds := fun s => s.forHouseOfPeoples = true }]
    deontic := .duty fun s c => ∀ g, c.share g = s.census1991 g }

/-- Hypothetical shares (not the census results): 25 % each in 1991; 70 % Bosniaks and 10 % each other group by
the last census. -/
def witness : Situation :=
  { body := .ministry, census1991 := fun _ => 25,
    lastCensus := fun g => if g = .bosniaks then 70 else 10, forHouseOfPeoples := false }

/-- Where the censuses differ for some group, no composition follows both. -/
theorem clash_of_differ {s : Situation} {g : Group} (h : s.lastCensus g ≠ s.census1991 g) (c : Conduct) :
    ¬ ((∀ g, c.share g = s.lastCensus g) ∧ (∀ g, c.share g = s.census1991 g)) :=
  fun ⟨h1, h2⟩ => h ((h1 g).symm.trans (h2 g))

theorem witness_differs : witness.lastCensus .bosniaks ≠ witness.census1991 .bosniaks := by decide

theorem unsettled_v1c : ¬ Settled cantonalLaw ustavV1c ∧ ¬ Settled ustavV1c cantonalLaw :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The USK Ministry of Internal Affairs staffs itself while Annex 7 is not fully implemented, and the canton's
national structure by the last census differs from that by the 1991 census: čl. 5 of the cantonal law requires the
shares of the last census, čl. V.1 tač. c of the FBiH Constitution those of 1991. A cantonal law against the
Federation's Constitution, no clause on priority: genuine, **if** the period before full implementation of Annex 7
is still running (the Constitution prevails; the cantonal rule is unconstitutional where it collides). -/
theorem conflict (h : annex7Pending.Holds witness) : GenuineConflict cantonalLaw ustavV1c :=
  ⟨witness, ⟨⟨trivial, fun e he => by cases he⟩, ⟨⟨rfl, h⟩, fun e he => by cases he⟩,
    clash_of_differ witness_differs⟩, unsettled_v1c⟩

/-- The same collision with čl. IX.11a. -/
theorem conflict_ix11a (h : annex7Pending.Holds witness) : GenuineConflict cantonalLaw ustavIX11a :=
  ⟨witness, ⟨⟨trivial, fun e he => by cases he⟩, ⟨⟨rfl, h⟩, fun e he => by cases he⟩,
    clash_of_differ witness_differs⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same collision with čl. IX.7 st. 1; staffing a ministry is not the election of delegates to the House of
Peoples, so Amendment CXXVIII does not take it out. -/
theorem conflict_ix7 (h : annex7Pending.Holds witness) : GenuineConflict cantonalLaw ustavIX7 := by
  refine ⟨witness, ⟨⟨trivial, fun e he => by cases he⟩, ⟨h, ?_⟩, clash_of_differ witness_differs⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩
  intro e he
  simp [ustavIX7] at he
  subst he
  intro h'
  cases h'

/-! ## Controls -/

/-- Where the two censuses give the same shares, one composition meets both. -/
theorem no_collision_same_shares (s : Situation) (h : ∀ g, s.lastCensus g = s.census1991 g) :
    ¬ Collide cantonalLaw ustavV1c s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨s.lastCensus⟩ ⟨fun _ => rfl, fun g => h g⟩

/-- The House of Peoples exception of Amendment CXXVIII defeats čl. IX.7 st. 1 only for that election. -/
theorem no_collision_house_of_peoples :
    ¬ Collide cantonalLaw ustavIX7 { witness with forHouseOfPeoples := true } :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, rfl⟩

end BihLaw.Findings.Bih0390CrossCheck
