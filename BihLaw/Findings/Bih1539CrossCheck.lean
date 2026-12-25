import BihLaw.Defeasible

/-!
# BIH-1539, second formalization (cross-check, MH-1421)

The conduct is whether an attorney in office serves as a member of a municipal election commission.

* State, čl. 2.12 st. 4: "Član općinske izborne komisije može biti predsjednik ili sudija redovnog suda, pravobranilac,
  sekretar općinskog vijeća, …, ako ispunjavaju uvjete određene članom 2.2 ovog zakona, a nemaju smetnji iz člana 2.3.
  ovog zakona." It names the attorney by office, so it speaks of a person who stays an attorney while being a member.
  St. 7 adds two obstacles. A deputy is not named and could enter only as one of the 'druge osobe'; the permission
  is limited here to the attorney.
* Canton, čl. 36 st. 5: "Pravobranitelj, odnosno njegov zamjenik, ne može obavljati drugu službu ili posao."
* Membership is 'služba ili posao': an appointment for seven years (čl. 2.4 st. 1), with the tasks of čl. 2.13 and "pravo
  na stalnu mjesečnu naknadu za svoj rad" (čl. 2.12 st. 9).

**The rulebook.** Čl. 36 st. 6 leaves it to a rulebook to determine "koja služba odnosno posao nije spojiv …, sukladno
odredbi stavka 5." St. 5 itself has no condition, and a rulebook made in accordance with it cannot narrow it: `conflict`
rests on the words of st. 5. One could also read st. 5 as working only through the rulebook. The rulebook (Narodne novine
Županije Zapadnohercegovačke 18/12) does not name election commissions; its čl. 4 forbids any other service or job "koji
bi mogli utjecati na njihovu samostalnost i objektivnost ili bi se time umanjio njihov ugled ili je inače nespojiv s
obnašanjem pravobraniteljske dužnosti", which only a body can determine, and čl. 5 and 6 (writing, conferences, teaching)
do not cover the membership. On that reading the conflict exists if the term is so determined
(`conflict_through_rulebook`).

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih1539CrossCheck

open BihLaw

structure Situation where
  /-- holds the office of attorney (canton, city or municipality in the canton) -/
  attorney : Bool
  /-- holds the office of deputy attorney there -/
  deputy : Bool
  /-- čl. 2.2 st. 1: has the right to vote -/
  voter : Bool
  /-- čl. 2.2 st. 2, 3: the education and the experience in elections the CEC requires -/
  qualified : Bool
  /-- čl. 2.3 st. 1: one of its five obstacles exists (barred from standing under čl. 1.6, 1.7 or 1.7a; member of a
  party's top body; elected or executive office; candidate at the last elections; penalty for an election offence) -/
  obstacle23 : Bool
  /-- čl. 2.12 st. 7: represents a political subject in the election, or was finally sentenced to six months or more -/
  obstacle212 : Bool
  deriving DecidableEq, Repr

/-- What the person does beside the office, as far as the two norms tell it apart. -/
inductive Conduct where
  | nothingElse
  | commissionMember
  | otherServiceOrJob
  deriving DecidableEq, Repr

/-- 'Druga služba ili posao' (čl. 36 st. 5). -/
def Conduct.isServiceOrJob : Conduct → Bool
  | .nothingElse => false
  | _ => true

def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article }

def obstacles : Exception Situation :=
  { source := izborni "čl. 2.12 st. 7", holds := fun s => s.obstacle212 = true }

/-- Čl. 2.12 st. 4. Conditions: an attorney; the conditions of čl. 2.2 met; no obstacle of čl. 2.3 (all in the paragraph's
own words); outside st. 7. Permission: to be a member. -/
def mayBeMember : Norm Situation Conduct where
  source := izborni "čl. 2.12 st. 4"
  scope s := s.attorney = true ∧ s.voter = true ∧ s.qualified = true ∧ s.obstacle23 = false
  exceptions := [obstacles]
  deontic := .permission fun _ c => c = .commissionMember

/-- Čl. 36 st. 5. Condition: an attorney or a deputy. Duty: no other service or job. -/
def noOtherJob : Norm Situation Conduct where
  source := zzh "čl. 36 st. 5"
  enacted := 20071013
  scope s := s.attorney = true ∨ s.deputy = true
  deontic := .duty fun _ c => c.isServiceOrJob = false

/-- Two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled mayBeMember noOtherJob ∧ ¬ Settled noOtherJob mayBeMember :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide for every attorney who is eligible under the election law. -/
theorem conflict_at {s : Situation} (h : mayBeMember.applies s) : GenuineConflictAt mayBeMember noOtherJob s :=
  ⟨⟨h, Norm.applies_of_no_exceptions rfl (.inl h.1.1), .commissionMember, rfl, by simp [Conduct.isServiceOrJob]⟩, unsettled⟩

/-- A municipal attorney with the right to vote, the required education and experience and none of the obstacles. -/
def witness : Situation :=
  { attorney := true, deputy := false, voter := true, qualified := true, obstacle23 := false, obstacle212 := false }

theorem witness_eligible : mayBeMember.applies witness := by
  simp [Norm.applies, mayBeMember, obstacles, witness]

/-- Witness: that attorney is a member of the municipal election commission. Čl. 2.12 st. 4 allows it; čl. 36 st. 5
forbids any other service or job. -/
theorem conflict : GenuineConflict mayBeMember noOtherJob := ⟨witness, conflict_at witness_eligible⟩

/-! ### The other reading: st. 5 only through the rulebook of st. 6 -/

def incompatible : OpenTerm Situation :=
  { term := "koji bi mogli utjecati na njihovu samostalnost i objektivnost ili bi se time umanjio njihov ugled ili je inače nespojiv s obnašanjem pravobraniteljske dužnosti"
    source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
        act := "Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja i zamjenika pravobranitelja"
        gazette := "Narodne novine Županije Zapadnohercegovačke 18/12", article := "čl. 4" }
    decidedBy := "the body deciding on a breach of the service (Assembly, city or municipal council, čl. 32 and 34 of the law)"
    why := "whether a membership could affect independence, objectivity or reputation is an evaluation" }

/-- Čl. 36 st. 5 read with st. 6: membership is forbidden where it is incompatible under čl. 4 of the rulebook. -/
def noIncompatibleJob : Norm Situation Conduct where
  source := zzh "čl. 36 st. 5, 6"
  enacted := 20071013
  scope s := (s.attorney = true ∨ s.deputy = true) ∧ incompatible.Holds s
  deontic := .duty fun _ c => c ≠ .commissionMember

/-- On this reading too the two conflict, if membership is determined to be incompatible with the office. -/
theorem conflict_through_rulebook (h : Determined [incompatible] witness) :
    GenuineConflict mayBeMember noIncompatibleJob :=
  ⟨witness, ⟨witness_eligible, Norm.applies_of_no_exceptions rfl ⟨.inl rfl, h _ (by simp)⟩,
    .commissionMember, rfl, fun hc => hc rfl⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1539CrossCheck
