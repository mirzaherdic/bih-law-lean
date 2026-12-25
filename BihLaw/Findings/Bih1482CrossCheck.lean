import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1482, cross-check (MH-1364)

Second formalization, written without reading `BihLaw.Findings.Bih1482` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1364 and the texts in `corpus/`:

* ZUP: Zakon o unutarnjim poslovima Kantona Središnja Bosna (3/97 … 4/05, amendments applied by the project);
* ZDS: Zakon o državnoj službi u Federaciji Bosne i Hercegovine, which Zakon o preuzimanju … (Službene novine
  Srednjobosanskog kantona 7/11) čl. 1 takes over "kao kantonalni zakon" and čl. 2 applies "u kantonalnim i općinskim
  organima državne službe". So both norms are cantonal laws. The law taken over is the text before 4/12; the
  provisions used here read the same in it (4/12 only renumbered čl. 52 st. 4 as st. 2).

**The texts.**

* ZUP čl. 61 st. 1 tač. 5: "Osim u slučajevima predviđenim zakonom kojim se uređuju radni odnosi djelatnika tijela uprave,
  ovlaštenoj službenoj osobi prestaje radni odnos i u slučaju ako: … se utvrdi da svojim radom, stručnim i drugim
  sposobnostima ne može odgovarati zahtjevima izvršavanja poslova i zadataka na koje je raspoređena ili ako ne ostvaruje
  predviđene rezultate rada."
* ZUP čl. 26 st. 2: authorised officials are staff working directly on operational tasks "i drugi djelatnici čiji poslovi i
  zadaci i odgovornosti su u neposrednoj svezi sa vršenjem ovih poslova i zadataka".
* ZDS čl. 18 st. 1 tač. a: "na stalni radni odnos do sticanja uvjeta za penziju, osim ako ovim zakonom nije drugačije
  utvrđeno".
* ZDS čl. 33 st. 7: after a negative rating the civil servant "s ciljem poboljšanja stanja, prolazi poseban program".
* ZDS čl. 33 st. 8: "Ukoliko su dvije uzastopne ocjene rada negativne, rukovodilac organa državne službe … razrješava
  dužnosti državnog službenika."
* ZDS čl. 51: employment ends "u sljedećim slučajevima", among them h) "dvije uzastopno negativne ocjene rada".

**Who.** ZDS čl. 5 st. 6 leaves out "pripadnike policije"; the Zakon o policijskim službenicima (12/06) čl. 137 ended the
ZUP provisions on what it regulates for police officials. Both norms are therefore about staff of the Ministry who are
civil servants and not police officials.

**Priority.** ZUP čl. 55 applies the laws on employment in the cantonal administration to the Ministry's staff "ako zakonom
nije drugačije propisano": a different rule of the ZUP goes first (`overrides`). ZDS čl. 47 applies "ostali zakoni" on
employment to a civil servant "osim ako ovim zakonom nije drugačije utvrđeno": a different rule of the ZDS goes first
(`overrides`), and the ZDS became cantonal law later (2 July 2011). The rules point in opposite directions, so neither
law is settled over the other. ZDS čl. 76 st. 2 only asks for contrary provisions to be harmonised; it repeals none.

**Reading.** ZUP čl. 61 adds grounds to those of the general law ('i u slučaju ako'), and ZDS čl. 18 admits only the
grounds the ZDS itself states. One finding that the results are not achieved is not one of them.
-/

namespace BihLaw.Findings.Bih1482CrossCheck

open BihLaw

def interiorLaw : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def civilServiceLaw : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- The other cases in which the ZDS itself ends employment (čl. 51; g also čl. 32 st. 3, e also čl. 36). Item h (two negative
ratings) is computed from the ratings. -/
inductive OtherGround where
  | a_resignation | b_ageOrForty | c_citizenshipLost | d_foreignCitizenship | e_redundancy | f_oathRefused
  | g_probationFailed | i_imprisonment | j_disciplinary | k_falseDocuments
  deriving DecidableEq

/-- An employee of the SBK Ministry of Internal Affairs. -/
structure Situation where
  /-- ZDS čl. 1 st. 2: appointed by decision to a post in a civil service body -/
  civilServant : Bool
  /-- ZDS čl. 5 st. 6; Zakon o policijskim službenicima čl. 2, 137 -/
  policeOfficial : Bool
  /-- ZUP čl. 26 st. 2, 3 -/
  authorisedOfficial : Bool
  /-- ZUP čl. 61 st. 1 tač. 5, first alternative: it is established that the person cannot meet the demands of the post -/
  foundUnableToMeetDemands : Bool
  /-- second alternative: it is established that the expected results of work are not achieved -/
  foundResultsNotAchieved : Bool
  /-- ZDS čl. 33: negative ratings in a row, up to now -/
  negativeRatingsInRow : Nat
  /-- ZDS čl. 18 st. 1 tač. a: the conditions for a pension are met -/
  pensionConditionsMet : Bool
  other : Option OtherGround

/-- What the Ministry does with the employment. -/
structure Conduct where
  endsEmployment : Bool
  /-- the special programme of ZDS čl. 33 st. 7 is held -/
  programme : Bool

/-- ZUP čl. 61 st. 1 tač. 5: once either failing is established, the employment of the authorised official ends. -/
def endForPoorResults : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := interiorLaw
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
        article := "čl. 61 st. 1 tač. 5" }
    enacted := 19970314
    scope := fun s => s.authorisedOfficial = true ∧ s.policeOfficial = false ∧
      (s.foundUnableToMeetDemands = true ∨ s.foundResultsNotAchieved = true)
    overrides := fun src => src.act = civilServiceLaw
    deontic := .duty fun _ c => c.endsEmployment = true }

/-- ZDS čl. 18 st. 1 tač. a with 33 st. 7: until the conditions for a pension are met the employment of a civil servant is not
ended, and after one negative rating the programme is held. Exceptions ("osim ako ovim zakonom nije drugačije
utvrđeno"): two negative ratings in a row (čl. 33 st. 8, 51 tač. h) and the other cases of čl. 51. -/
def permanentEmployment : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law
        act := civilServiceLaw
        gazette := "Službene novine Srednjobosanskog kantona 7/11"
        article := "čl. 1 (ZDS čl. 18 st. 1 tač. a, 33 st. 7)" }
    enacted := 20110702
    scope := fun s => s.civilServant = true ∧ s.policeOfficial = false ∧ s.pensionConditionsMet = false
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := civilServiceLaw
            gazette := "Službene novine Srednjobosanskog kantona 7/11"
            article := "čl. 1 (ZDS čl. 33 st. 8, 51 tač. h)" }
         holds := fun s => 2 ≤ s.negativeRatingsInRow },
       { source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := civilServiceLaw
            gazette := "Službene novine Srednjobosanskog kantona 7/11"
            article := "čl. 1 (ZDS čl. 51 tač. a–g, i–k)" }
         holds := fun s => s.other.isSome = true }]
    overrides := fun src => src.act = interiorLaw
    deontic := .duty fun s c => c.endsEmployment = false ∧ (s.negativeRatingsInRow = 1 → c.programme = true) }

/-- ZUP čl. 55 points to the interior law; the later date and ZDS čl. 47 point to the civil service law. -/
theorem unsettled : ¬ Settled endForPoorResults permanentEmployment ∧ ¬ Settled permanentEmployment endForPoorResults :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩,
   fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- They collide wherever both govern: the employment cannot both end and go on. -/
theorem collide {s : Situation} (ha : endForPoorResults.applies s) (hb : permanentEmployment.applies s) :
    Collide endForPoorResults permanentEmployment s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, h2, _⟩
  have h1 : c.endsEmployment = true := h1
  rw [h1] at h2
  cases h2

/-- A civil servant of the Ministry whose tasks are directly connected with operational police work, not a police official.
After one negative rating it is established that the expected results are not achieved; no case of ZDS čl. 51 is met. -/
def witness : Situation :=
  { civilServant := true, policeOfficial := false, authorisedOfficial := true, foundUnableToMeetDemands := false
    foundResultsNotAchieved := true, negativeRatingsInRow := 1, pensionConditionsMet := false, other := none }

/-- ZUP čl. 61 ends the employment at once; under the ZDS it goes on, with the programme, until a second negative rating. -/
theorem conflict : GenuineConflict endForPoorResults permanentEmployment := by
  refine ⟨witness, collide ⟨⟨rfl, rfl, Or.inr rfl⟩, ?_⟩ ⟨⟨rfl, rfl, rfl⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he
  · intro e he
    simp only [permanentEmployment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]

/-- After two negative ratings in a row the ZDS lets the employment end too: no conflict there. -/
theorem no_conflict_after_two (s : Situation) (h : 2 ≤ s.negativeRatingsInRow) :
    ¬ GenuineConflictAt endForPoorResults permanentEmployment s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self .., h⟩)

end BihLaw.Findings.Bih1482CrossCheck
