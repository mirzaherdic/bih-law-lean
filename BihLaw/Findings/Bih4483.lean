import BihLaw.Defeasible

/-!
# BIH-4483: war honours that the law of Zapadnohercegovački kanton leaves out

Formalized in MH-3794.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (70/05 to 6/26):

* čl. 2 st. 1: the holder is a citizen of BiH who in the period of čl. 1 showed courage or stood out, 'pa mu je u skladu sa propisima dodijeljeno ratno priznanje
  ili odlikovanje', with a list of twenty: the badge 'Zlatni ljiljan', orders, medals and police honours beside the five orders of the HVO. Čl. 1: 'dodijeljena ili
  uručena do 01.02.2000. godine'.
* čl. 3 st. 1: 'Lica iz člana 2. ovog Zakona imaju pravo na sva prava regulirana Zakonom o pravima branilaca i članova njihovih porodica … i drugim propisima iz oblasti
  boračko-invalidske zaštite, kao i pravo na: …' fifteen rights of its own.
* exceptions: čl. 5 st. 9 (honours not given under čl. 1 and 2), čl. 17 st. 1 (the cases of čl. 36 and 37 of the veterans' law).

Zapadnohercegovački kanton, Zakon o dopunskim pravima branitelja i članova njihovih obitelji (3/20 to 22/22):

* čl. 1: the supplementary rights of five groups, among them 'd) dobitnika ratnih priznanja ili odličja', resident in the canton, 'kao i druga pitanja iz područja
  braniteljsko-invalidske zaštite';
* čl. 8: 'Dobitnik ratnog priznanja ili odličja, smatra se državljanin Bosne i Hercegovine, koji je … sukladno s propisima dodijeljeno ratno priznanje ili odličje: a)
  Medalja otpora, b) Red hrvatskog trolista, c) Red bana Jelačića, d) Red Nikole Šubića Zrinjskog, e) Red kneza Domagoja s ogrlicom, f) Red hrvatskog pletera.'
* čl. 31 st. 1: 'Osobe iz članka 1. ovog Zakona koje se nalaze u stanju socijalne potrebe i u izvanrednim okolnostima prouzročenim višom silom imaju pravo na jednokratnu
  novčanu pomoć koju će sukladno osiguranim proračunskim sredstvima dodijeliti Ministarstvo branitelja.'
* čl. 49 st. 1: rights only where they cannot be had on another ground.

**Čl. 4 of the federal law does not decide.** It has the cantons lay down the rights of čl. 3 items 1 to 13. The proof rests on the opening words of čl. 3 instead: all
rights of the other rules on veterans' protection. The aid of čl. 31 is such a right, is in none of the fifteen items, and was not found in the three federal laws on
veterans. So neither 'the canton has not laid the right down yet' nor 'the federal right stays beside the cantonal one' (the ground on which BIH-4396 and BIH-4484
are rejected) answers it: the federal law gives the holder the cantonal right itself.

**The readings.** (1) 'All rights regulated by other rules' is read as putting every holder of čl. 2 among the persons entitled, under the other conditions of those rules (need,
money, residence). If it gave the rights only to the holders those rules name, it would give nothing and nothing would collide (`no_collision_if_only_as_named`).
(2) A right of 'persons of čl. 1' is read as barring the ministry from paying anyone else. Both are inferences.

**Priority.** Two legal orders, no clause by which either yields.
-/

namespace BihLaw.Findings.Bih4483

open BihLaw

inductive Honour where
  | zlatniLjiljan
  /-- another honour of the federal list that the cantonal list leaves out -/
  | otherFederalOnly
  | medaljaOtpora
  | hrvatskiTrolist
  | banJelacic
  | nikolaSubicZrinjski
  | knezDomagoj
  | hrvatskiPleter
  | noHonour
  deriving DecidableEq, Repr

/-- The federal list, čl. 2 st. 1. -/
def Honour.federal : Honour → Bool
  | .noHonour => false
  | _ => true

/-- The cantonal list, čl. 8. -/
def Honour.cantonal : Honour → Bool
  | .zlatniLjiljan | .otherFederalOnly | .noHonour => false
  | _ => true

/-- A person who asks the canton's ministry for the one-off aid of čl. 31. -/
structure Claimant where
  honour : Honour
  /-- a citizen of BiH, given the honour under the rules, for deeds between 18. 9. 1991 and 23. 12. 1995 -/
  dulyGiven : Bool
  /-- given or handed over by 1. 2. 2000 (federal čl. 1) -/
  givenInTime : Bool
  /-- a case of čl. 36 or 37 of the federal veterans' law -/
  barred : Bool
  /-- residence in the canton -/
  resident : Bool
  /-- social need and extraordinary circumstances caused by force majeure -/
  inNeed : Bool
  /-- the canton's budget has the money -/
  moneySecured : Bool
  /-- the same aid can be had on another ground (čl. 49 st. 1) -/
  otherGround : Bool
  /-- in another group of čl. 1 (war invalid, demobilised defender as the cantonal law defines them, family) -/
  otherGroup : Bool
  deriving Repr

/-- Whether the ministry gives the aid. -/
abbrev Gives := Bool

/-- The conditions of the right itself, čl. 1, 31 st. 1 and 49 st. 1. -/
def Claimant.meetsConditions (s : Claimant) : Prop :=
  s.resident = true ∧ s.inNeed = true ∧ s.moneySecured = true ∧ s.otherGround = false

/-- A holder by čl. 8 of the cantonal law. -/
def Claimant.cantonalHolder (s : Claimant) : Prop := s.honour.cantonal = true ∧ s.dulyGiven = true

/-- Čl. 1, 2 st. 1 and 3 st. 1 of the federal law, applied to the right of cantonal čl. 31; `named` is what the reading adds. -/
def allRightsWith (named : Claimant → Prop) : Norm Claimant Gives :=
  let src (article : String) : Source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
      gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article }
  { source := src "čl. 2 st. 1, čl. 3 st. 1"
    scope := fun s => (s.honour.federal = true ∧ s.meetsConditions) ∧ named s
    exceptions :=
      [ { source := src "čl. 5 st. 9", holds := fun s => s.dulyGiven = false ∨ s.givenInTime = false },
        { source := src "čl. 17 st. 1", holds := fun s => s.barred = true } ]
    deontic := .duty fun _ c => c = true }

/-- The reading adopted: every holder of federal čl. 2. -/
def allRights : Norm Claimant Gives := allRightsWith fun _ => True

/-- Cantonal čl. 8 with čl. 1 and 31 st. 1 (quoted above): the aid goes to persons of čl. 1 only. -/
def onlyPersonsOfArticleOne : Norm Claimant Gives :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
        gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article := "čl. 8" }
    scope := fun _ => True
    deontic := .duty fun s c => c = true → s.resident = true ∧ (s.cantonalHolder ∨ s.otherGroup = true) }

/-- A holder of the 'Zlatni ljiljan' who lives in the canton and whose home was destroyed by a flood. -/
def witness : Claimant :=
  { honour := .zlatniLjiljan, dulyGiven := true, givenInTime := true, barred := false, resident := true, inNeed := true, moneySecured := true
    otherGround := false, otherGroup := false }

/-- The holder asks for the one-off aid. The federal law gives every holder of a listed honour the rights of the rules on veterans' protection, this one among them;
by čl. 8 of the cantonal law the person holds no war honour and, having served in the Army of the Republic of BiH, is in no other group of čl. 1 either (BIH-4482). -/
theorem conflict : GenuineConflict allRights onlyPersonsOfArticleOne := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [allRights, allRightsWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [witness]
  · intro c ⟨hf, hk⟩
    have h := (hk hf).2
    simp [Claimant.cantonalHolder, Honour.cantonal, witness] at h

/-- Control, the reading not taken: the federal law gives the rights of other rules only to the holders those rules name. -/
theorem no_collision_if_only_as_named (s : Claimant) :
    ¬ Collide (allRightsWith fun s => s.cantonalHolder ∨ s.otherGroup = true) onlyPersonsOfArticleOne s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => ⟨hc.1.1.1.2.1, hc.1.1.2⟩⟩

/-- Control: a holder of one of the six honours of čl. 8, or a person in another group of čl. 1, gets the aid under both laws. -/
theorem no_collision_for_persons_of_article_one (s : Claimant) (h : s.cantonalHolder ∨ s.otherGroup = true) :
    ¬ Collide allRights onlyPersonsOfArticleOne s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => ⟨hc.1.1.1.2.1, h⟩⟩

end BihLaw.Findings.Bih4483
