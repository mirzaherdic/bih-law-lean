import BihLaw.Defeasible

/-!
# BIH-3147: returned emigrant whose citizenship of the former Yugoslavia was unjustly taken: no citizenship without proof that the present citizenship ended (RS evidence rulebook 86/14 čl. 8 st. 1, čl. 9 st. 3) vs that condition does not apply (Zakon o državljanstvu RS čl. 40)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 13 st. 1: 'Lica koja imaju pravo da dobiju državljanstvo Republike Srpske na osnovu zahtjeva uz ispunjavanje uslova iz člana 11. ovog zakona su: a)
  iseljenici koji su se vratili u Republiku Srpsku, b) prva i druga generacija potomaka lica navedenih u tački 1. ovog člana, koje su se vratile …'
* Law čl. 40: 'Zahtjev iz člana 11. stav 1. tačka đ) ovog zakona ne odnosi se na iseljenike koji ispunjavaju uslove iz člana 14. ovog zakona i kojima je prije
  stupanja na snagu ovog zakona nepravično oduzeto državljanstvo bivše SFRJ, odnosno bivše Kraljevine Jugoslavije, a takođe ni na prvu i drugu generaciju
  njihovih potomaka.' Tač. đ: 'da mu prestane ranije državljanstvo prije sticanja državljanstva Republike Srpske …'. Čl. 14: who left Republika Srpska or the
  former Bosnia and Herzegovina to settle abroad for good.
* Rulebook čl. 8 st. 1: a foreigner who applies under 'чл. 11, 12, 13, 15. и 28.' of the law gets 'гаранција да ће стећи држављанство Републике Српске ако
  испуњава Законом прописане услове **и ако му престане раније (страно) држављанство**'.
* Rulebook čl. 9 st. 3: 'Ако лице из члана 8. овог правилника не достави доказ о престанку ранијег држављанства у року важења гаранције, поступак се обуставља,
  осим у случају из члана 11. став 2.' Čl. 11 st. 1 frees citizens of treaty states and applicants under čl. 16; st. 2 those whom the Ministry of Civil Affairs
  allows to keep their citizenship. Čl. 40 of the law is named nowhere.

**When they collide.** The law frees these emigrants from tač. đ, not from tač. k ('da ima važeću garanciju'). So the witness holds a guarantee that is still
valid: every condition of the law is met and citizenship may be granted; under the rulebook the guarantee leads to citizenship only once the earlier one has
ended, and without proof the procedure can end only in its discontinuance. After the two years the guarantee is no longer valid, and with tač. k kept the law allows no
grant either (`no_collision_after_term`). If k is read as following đ (the doubt of BIH-3145), these persons need no guarantee and the collision reaches the
time after the term too (`conflict_after_term_if_k_follows_dj`). So the finding stands on either reading of k.

**The other readings.** The words 'ако испуњава Законом прописане услове' may bring in čl. 40, but the end of the citizenship stands next to them as a condition of
its own. The case of čl. 11 st. 2 (giving up a citizenship is not allowed or cannot reasonably be asked, 'ратно стање и друге ванредне околности') may be stretched to
whom the law itself does not ask; then nothing collides (`no_collision_if_freed`).

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition.

Modelling choices.
* Situation: an applicant who meets the other conditions of čl. 11, and against whom nothing speaks under its st. 2; they are the same under both norms.
* 'Nepravično oduzeto' is an `OpenTerm`; the theorem takes as given that the ministry finds it so.
* Spouses of emigrants (čl. 13 st. 2) are not in čl. 40.
-/

namespace BihLaw.Findings.Bih3147

open BihLaw

/-- How the applicant is tied to the emigrant of čl. 14. -/
inductive Tie where
  | emigrant
  | child
  | grandchild
  | spouse
  deriving DecidableEq, Repr

inductive Guarantee where
  /-- none was issued -/
  | absent
  | valid
  /-- its two years are over -/
  | expired
  deriving DecidableEq, Repr

/-- An applicant who meets the other conditions of čl. 11. -/
structure Applicant where
  tie : Tie
  /-- returned to Republika Srpska -/
  returned : Bool
  /-- has a foreign citizenship -/
  foreignCitizen : Bool
  /-- of a state with a treaty on dual citizenship -/
  treatyState : Bool
  /-- allowed to keep it by the Ministry of Civil Affairs (rulebook čl. 11 st. 2, 3) -/
  freed : Bool
  guarantee : Guarantee
  /-- proof that the foreign citizenship ended was handed in -/
  proofOfEnd : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | granted
  | refused
  | discontinued
  /-- still open -/
  | pending
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- Law čl. 40. -/
def unjustlyTaken : OpenTerm Applicant :=
  { term := "nepravično oduzeto državljanstvo bivše SFRJ, odnosno bivše Kraljevine Jugoslavije"
    source := law "čl. 40"
    decidedBy := "the Ministry of Administration and Local Self-Government, which decides on the application (čl. 31 st. 1), under review by the court"
    why := "the law does not say when a citizenship was taken unjustly" }

/-- Čl. 40 with čl. 13 st. 1 (quoted above); `k` is what the reading asks about the guarantee. Conditions encoded: an emigrant or a descendant of the first or
second generation, returned; the emigrant's citizenship was unjustly taken; a foreign citizenship that has not been shown to end. Allowed: citizenship is
granted. -/
def mayKeepWith (k : Applicant → Prop) : Norm Applicant Outcome :=
  { source := law "čl. 40"
    scope := fun s => s.tie ≠ .spouse ∧ s.returned = true ∧ unjustlyTaken.Holds s ∧ s.foreignCitizen = true ∧ s.proofOfEnd = false ∧ k s
    deontic := .permission fun _ o => o = .granted }

/-- With tač. k kept, as the law writes it. -/
def mayKeep : Norm Applicant Outcome := mayKeepWith fun s => s.guarantee = .valid

/-- Rulebook čl. 9 st. 3 with čl. 8 st. 1 (quoted above). Conditions encoded: a foreigner who applied under čl. 13, the ground looked at here, and was given
a guarantee; no proof of the end. Exceptions: čl. 11 st. 2 (named in the paragraph) and st. 1. Compliant: citizenship is not granted, and once the
guarantee has run out the procedure is discontinued. -/
def onlyAfterEnd : Norm Applicant Outcome :=
  { source := rulebook "čl. 9 st. 3"
    scope := fun s => s.foreignCitizen = true ∧ s.guarantee ≠ .absent ∧ s.proofOfEnd = false
    exceptions := [{ source := rulebook "čl. 11 st. 2", holds := fun s => s.freed = true },
      { source := rulebook "čl. 11 st. 1", holds := fun s => s.treatyState = true }]
    deontic := .duty fun s o => o ≠ .granted ∧ (s.guarantee = .expired → o = .discontinued) }

theorem unsettled (k : Applicant → Prop) :
    ¬ Settled (mayKeepWith k) onlyAfterEnd ∧ ¬ Settled onlyAfterEnd (mayKeepWith k) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The daughter of a man who emigrated from Banja Luka to Canada and was stripped of the citizenship of the SFRJ. She returned to Banja Luka, is a citizen of
Canada, and has a guarantee (`g`) but no proof that her citizenship ended. -/
def daughter (g : Guarantee) : Applicant := ⟨.child, true, true, false, false, g, false⟩

theorem onlyAfterEnd_applies {g : Guarantee} (hg : g ≠ .absent) : onlyAfterEnd.applies (daughter g) := by
  refine ⟨⟨rfl, hg, rfl⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'

/-- Witness: `daughter .valid`. The law lets the ministry make her a citizen while she stays a Canadian; the rulebook does not until that citizenship has
ended. Taken as given: her father's citizenship was unjustly taken. -/
theorem conflict (h : unjustlyTaken.Holds (daughter .valid)) : GenuineConflict mayKeep onlyAfterEnd :=
  ⟨daughter .valid,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, h, rfl, rfl, rfl⟩, onlyAfterEnd_applies (by decide), .granted, rfl,
      fun hd => hd.1 rfl⟩,
    unsettled _⟩

/-- Control: after the term the law's own tač. k is no longer met, and nothing collides. -/
theorem no_collision_after_term (s : Applicant) (h : s.guarantee = .expired) : ¬ Collide mayKeep onlyAfterEnd s :=
  fun ⟨hl, _, _⟩ => Guarantee.noConfusion (h.symm.trans hl.1.2.2.2.2.2)

/-- If k follows đ, and these persons need no guarantee, the discontinuance after the term collides too. -/
theorem conflict_after_term_if_k_follows_dj (h : unjustlyTaken.Holds (daughter .expired)) :
    GenuineConflict (mayKeepWith fun _ => True) onlyAfterEnd :=
  ⟨daughter .expired,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, h, rfl, rfl, trivial⟩, onlyAfterEnd_applies (by decide), .granted, rfl,
      fun hd => hd.1 rfl⟩,
    unsettled _⟩

/-- Control: nothing collides where the applicant was freed under rulebook čl. 11 st. 2. -/
theorem no_collision_if_freed (s : Applicant) (h : s.freed = true) : ¬ Collide mayKeep onlyAfterEnd s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih3147
