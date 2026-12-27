import BihLaw.Defeasible

/-!
# BIH-3499, second formalization (MH-2555)

Written from the claim and the articles alone. The minister's rulebook on hiring in public secondary schools of Republika Srpska (24/19)
čl. 5 st. 1 tač. 4: a candidate must not have been convicted of, among others, an offence of trafficking in persons ("трговине људима"). The
RS Krivični zakonik: legal consequences of a conviction can be laid down only by a law (čl. 86 st. 3), a ban on certain work in legal persons
is such a consequence (čl. 87 st. 2 tač. 1), it lasts at most five years (čl. 88 st. 2), and otherwise the person enjoys all rights after
the sentence (čl. 89 st. 4).

What carries the result:

* **No law lays this ban down.** The school law bars from work in a school whoever was convicted of offences against official duty, sexual
  integrity, sexual abuse of a child, forgery of a public document and drug offences, or is in the register of child sexual abuse (čl. 102
  st. 4). Trafficking in persons (code čl. 145) stands among the offences against freedoms and rights of citizens (glava XIII). The special
  conditions for teachers (čl. 104 st. 1) and what the law lets the rulebook settle (čl. 108 st. 5 and 6: procedure and scoring) name no
  conviction either. The general labour law asks for conditions of a special law or of the employer's own acts (Zakon o radu čl. 26); the
  minister's rulebook is neither, and whether an employer could add such a ban is not at issue here.
* **A bylaw against a law.** Neither its later date nor its narrower case settles that (`unsettled_of_rank_ne`).
* **The ban is a consequence of the conviction**, though it is worded as a general condition for candidates: an inference. If it only
  described the post, nothing would collide (`no_conflict_if_condition_of_post`).
* An erased conviction leaves the person "neosuđivan" (čl. 89 st. 1), outside the rulebook's ban.
-/

namespace BihLaw.Findings.Bih3499CrossCheck

inductive Sentence where
  | prison
  | fine
  | suspended
  | released
  deriving Repr, DecidableEq

/-- What the candidate was convicted of. -/
inductive Offence where
  /-- Trafficking in adults, code čl. 145. -/
  | traffickingInAdults
  /-- An offence listed in čl. 102 st. 4 of the school law. -/
  | listedInSchoolLaw
  /-- Another offence the rulebook names (against dignity or morals, violence against a child). -/
  | otherNamedInRulebook
  | other
  deriving Repr, DecidableEq

/-- A candidate in a public competition for a post in a public secondary school. -/
structure Situation where
  /-- The post is that of a teacher, expert associate, secretary or accountant (rulebook čl. 2, school law čl. 106 st. 1). -/
  coveredPost : Bool
  /-- The candidate meets every other condition of the laws and is first on the list (school law čl. 104, 108 st. 3). -/
  otherwiseFirst : Bool
  convicted : Bool
  erased : Bool
  offence : Offence
  /-- The offence is laid down in a law of Republika Srpska (code čl. 16). -/
  offenceOfRsLaw : Bool
  sentence : Sentence
  /-- The prison sentence has been served, remitted or is time-barred. -/
  punishmentOver : Bool
  /-- Full years since then. -/
  yearsSince : Nat
  /-- Entered in the register of persons convicted of sexual abuse of children (school law čl. 102 st. 4). -/
  inRegister : Bool
  /-- Criminal proceedings for an offence named in the school law or the rulebook are running. -/
  proceedings : Bool
  /-- A security measure restricts the right (code čl. 89 st. 4). -/
  securityMeasure : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | hire
  | exclude
  deriving Repr, DecidableEq

def rulebook : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем"
    gazette := "Službeni glasnik Republike Srpske 24/19", article := "čl. 5 st. 1 tač. 4" }

def code (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

def schoolLaw : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju"
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article := "čl. 102 st. 4" }

/-- Čl. 5 st. 1: "Општи услови које кандидат треба да испуњава приликом пријављивања на јавни конкурс су: … 4) да није осуђиван
правоснажном пресудом за кривична дјела учињена против достојанства личности, морала, службене дужности, трговине људима, злостављања
дјетета, полног и другог насиља над дјететом или малољетним лицем, злоупотребе опојних средстава". -/
def exclusion : Norm Situation Conduct :=
  { source := rulebook, enacted := 20190330
    scope := fun s => s.coveredPost = true ∧ s.convicted = true ∧ s.erased = false ∧ s.offence ≠ .other
    deontic := .duty fun _ c => c = .exclude }

/-- "osim onih koja su im ograničena … usljed nastupanja pravne posljedice osude" (čl. 89 st. 4): only one that a law lays down (čl. 86
st. 3), here čl. 102 st. 4 of the school law: "Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv
njega pokrenut krivični postupak za krivična djela učinjena protiv službene dužnosti, protiv polnog integriteta, seksualnog zlostavljanja i
iskorištavanja djeteta, falsifikovanje javne isprave, nedozvoljena proizvodnja i promet opojnih droga, omogućavanje uživanja opojnih droga,
niti lice koje se vodi u Registru". Whether the code's limits cut this bar down in turn is left out: it is taken at full strength. -/
def barredBySchoolLaw : Exception Situation :=
  { source := schoolLaw
    holds := fun s => s.offence = .listedInSchoolLaw ∨ s.inRegister = true ∨ s.proceedings = true }

/-- "osim onih koja su im ograničena usljed izrečene mjere bezbjednosti" (čl. 89 st. 4). -/
def measure : Exception Situation :=
  { source := code "čl. 89 st. 4", holds := fun s => s.securityMeasure = true }

/-- Čl. 86 st. 3: "Pravne posljedice osude mogu se odrediti samo zakonom i nastupaju po sili zakona kojim su propisane." Čl. 89 st. 4:
"Poslije izdržane, oproštene ili zastarjele kazne zatvora … osuđena lica i prije rehabilitacije uživaju sva prava utvrđena ustavom, zakonima
ili drugim propisima". The right is that of the first candidate on the list to be hired ("Direktor je dužan da primi u radni odnos prvog
kandidata sa rang-liste", school law čl. 108 st. 3). -/
def mayBeHired : Norm Situation Conduct :=
  { source := code "čl. 86 st. 3; čl. 87 st. 2 tač. 1; čl. 89 st. 4", enacted := 20170718
    scope := fun s =>
      s.convicted = true ∧ s.offenceOfRsLaw = true ∧ (s.sentence = .prison → s.punishmentOver = true) ∧
      s.coveredPost = true ∧ s.otherwiseFirst = true
    exceptions := [barredBySchoolLaw, measure]
    deontic := .permission fun _ c => c = .hire }

/-- A teacher sentenced to four years for trafficking in adults for their labour, served two years ago. -/
def witness : Situation :=
  { coveredPost := true, otherwiseFirst := true, convicted := true, erased := false, offence := .traffickingInAdults
    offenceOfRsLaw := true, sentence := .prison, punishmentOver := true, yearsSince := 2, inRegister := false, proceedings := false
    securityMeasure := false }

theorem unsettled : ¬ Settled mayBeHired exclusion ∧ ¬ Settled exclusion mayBeHired :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem mayBeHired_applies {s : Situation} (h : mayBeHired.scope s) (hb : ¬ barredBySchoolLaw.holds s) (hm : ¬ measure.holds s) :
    mayBeHired.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp only [mayBeHired, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hb hs
  · exact hm hs

/-- **BIH-3499.** The code leaves the candidate of the witness situation the right to be hired, since no law bars them; the rulebook
excludes them. -/
theorem conflict : GenuineConflict mayBeHired exclusion :=
  ⟨witness, ⟨mayBeHired_applies ⟨rfl, rfl, fun _ => rfl, rfl, rfl⟩ (by simp [barredBySchoolLaw, witness]) (by simp [measure, witness]),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, .hire, rfl, fun h => by cases h⟩, unsettled⟩

/-- Six years after the sentence not even a law could keep the ban (čl. 88 st. 2); the conviction is erased only after ten (čl. 90). -/
theorem conflict_after_six_years : GenuineConflictAt mayBeHired exclusion { witness with yearsSince := 6 } :=
  ⟨⟨mayBeHired_applies ⟨rfl, rfl, fun _ => rfl, rfl, rfl⟩ (by simp [barredBySchoolLaw, witness]) (by simp [measure, witness]),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, .hire, rfl, fun h => by cases h⟩, unsettled⟩

/-- Control: for an offence the school law lists, the rulebook repeats a ban that a law lays down, and nothing collides. -/
theorem no_collision_if_listed {s : Situation} (h : s.offence = .listedInSchoolLaw) : ¬ GenuineConflictAt mayBeHired exclusion s :=
  not_genuine_of_defeated (Or.inl ⟨barredBySchoolLaw, List.mem_cons_self .., Or.inl h⟩)

/-- Control: the clean record as a condition of the post and no "pravna posljedica osude". -/
def withoutConditionOfPost : Norm Situation Conduct :=
  { mayBeHired with exceptions := [{ source := rulebook, holds := fun s => s.convicted = true }] }

theorem no_conflict_if_condition_of_post : ¬ GenuineConflict withoutConditionOfPost exclusion := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.2.1⟩) hg

end BihLaw.Findings.Bih3499CrossCheck
