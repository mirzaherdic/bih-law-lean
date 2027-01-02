import BihLaw.Findings.Bih4007

/-!
# BIH-4008: the holder of an approval to acquire a weapon in Županija Posavska convicted of a listed offence, also with a fine or a suspended sentence, loses it and is refused a new one (Zakon o oružju i streljivu čl. 11 st. 2 tač. c, čl. 18 st. 1, čl. 20 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3530, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken) and the list of offences of BIH-4007. This module adds the cantonal law.

**The cantonal law.** Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25.
* čl. 11 st. 2 tač. c: 'da nije pravomoćno osuđena za kaznena djela protiv: BiH, FBiH, vrijednosti zaštićenih međunarodnim pravom, života i tijela, opće
  sigurnosti ljudi i imovine, te za kaznena djela koja u sebi sadrže elemente nasilja, a sadržani su u kaznenim djelima protiv: imovine, slobode i prava čovjeka i
  građanina, spolne slobode i ćudoređa, braka, obitelji i mladeži, pravosuđa, javnog reda i pravnog poretka, službene i druge odgovorne dužnosti, oružanih snaga
  BiH'.
* čl. 11 st. 1: 'Nadležni organ izdaje fizičkoj osobi odobrenje za nabavku oružja ukoliko ispunjava opće i posebne uvjete.' Čl. 18 st. 1: 'Odobrenje za nabavku
  oružja izdaje se fizičkoj osobi koja ispunjava uvjete iz članka 11.' So who fails one gets none (an inference from both).
* čl. 20 st. 1: 'Odobrenje za nabavku oružja oduzet će se ako poslije izdavanja odobrenja nastupi neki od razloga iz članka 11. stavak (2) točke b), c), …'.
* čl. 42 st. 1: 'Oružje i streljivo, kao i isprave o registraciji oružja, nadležna policijska stanica rješenjem će se oduzeti ako nastupi neki od razloga iz članka
  11. stavak (2) točke b), c), …'. St. 2: 'Izuzetno od stavka (1) … u slučajevima iz članka 11. stavak (2) točke c), d) i f) … za delikte s blažim posljedicama i s
  tim u svezi da se ne radi o povratnicima nadležna policijska stanica će cijeniti opravdanost potrebe izricanja zaštitne mjere oduzimanja oružja, streljiva i
  isprava o registraciji oružja.'
* čl. 3: the law does not cover weapons of the named services.

**The claim rests on čl. 20 st. 1.** Čl. 42 st. 2 is an exception of its st. 1 only: it speaks of registered weapons and their papers, and čl. 20 has nothing like it.
Where it holds, the station can leave the papers, and nothing collides (`no_collision_if_weighed`). It does not hold for a 'povratnik', whatever the results: there
st. 1 stays an order (`conflict_papers`). 'Razlozi iz članka 11.' are worded there as conditions: the ground is that the condition is not met.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4008

open BihLaw Bih1792 Bih3999 Bih4007

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- čl. 20 st. 1 with čl. 11 st. 2 tač. c. Conditions: an approval held, not yet used; convicted since, of a listed offence. Exception: čl. 3. -/
def approvalTaken : Norm Offender Measure := onOffender (loss (zp "čl. 20 st. 1") (zp "čl. 3") .approval (NotMet Nothing)) ListedCase

/-- čl. 42 st. 2 (quoted above): milder results and no repeat offender; then the station weighs the need. -/
def weighed : Exception Offender :=
  { source := zp "čl. 42 st. 2", holds := fun o => o.milderResults = true ∧ o.repeatOffender = false }

/-- čl. 42 st. 1 with čl. 11 st. 2 tač. c. Conditions: the owner has the papers; convicted since, of a listed offence. Exceptions: čl. 3, čl. 42 st. 2. -/
def papersTaken : Norm Offender Measure :=
  onOffender (loss (zp "čl. 42 st. 1") (zp "čl. 3") .weaponPapers (NotMet Nothing)) ListedCase [weighed]

/-- čl. 18 st. 1 with čl. 11 st. 2 tač. c. Conditions: an application; convicted of a listed offence. Exception: čl. 3. -/
def applicationRefused : Norm Offender Decision := onOffender (refusal (zp "čl. 18 st. 1") (zp "čl. 3") (NotMet Nothing)) ListedCase

/-- The witness in words: an adult with an approval to acquire a weapon, still valid and not used, gets a suspended sentence for grave bodily injury by negligence (KZ
čl. 172 st. 5, 'kaznom zatvora do tri godine'), an offence against 'život i tijelo'; the judgment has just become final and nothing else speaks against them.
Čl. 20 st. 1 orders the approval taken; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets no such consequence follow a suspended sentence. -/
theorem conflict : GenuineConflict (onOffender noLoss) approvalTaken :=
  lift "Posavski" .lifeAndBody (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (owner_conflict "Posavski" rfl id .approval .suspended trivial (by decide))

/-- The same holder fined for light bodily injury (KZ čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'), also with milder results and no earlier
conviction: čl. 20 leaves nothing to weigh. -/
theorem conflict_fine : GenuineConflict (onOffender noLoss) approvalTaken :=
  lift "Posavski" .lifeAndBody (by simp [Listed]) true false rfl id rfl id (fun _ _ h => nomatch h)
    (owner_conflict "Posavski" rfl id .approval .fine trivial (by decide))

/-- The papers of a registered weapon, for a repeat offender fined for light bodily injury: čl. 42 st. 2 does not reach them. -/
theorem conflict_papers : GenuineConflict (onOffender noLoss) papersTaken :=
  lift "Posavski" .lifeAndBody (by simp [Listed]) true true rfl id rfl id
    (fun _ _ he h => by cases List.mem_singleton.1 he; exact Bool.noConfusion h.2)
    (owner_conflict "Posavski" rfl id .weaponPapers .fine trivial (by decide))

/-- A person fined for light bodily injury paid the fine a year ago and applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onOffender (onPerson noConsequence)) applicationRefused :=
  lift "Posavski" .lifeAndBody (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (refusal_after_fine "Posavski" rfl id (fun _ h => nomatch h))

/-- A person who served six years for robbery (an offence against property with violence) eleven years ago applies for an approval; whether or not the bar is a legal
consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onOffender (onPerson (rehabilitationUnder ⟨isConsequence, true⟩))) applicationRefused :=
  lift "Posavski" .propertyWithViolence (by simp [Listed]) false false rfl id rfl id (fun _ _ h => nomatch h)
    (refusal_after_prison isConsequence "Posavski" rfl id (fun _ h => nomatch h))

/-- Milder results and no repeat offender: the station weighs, so nothing collides over the papers. -/
theorem no_collision_if_weighed (n : Norm Offender Measure) {o : Offender} (hm : o.milderResults = true) (hr : o.repeatOffender = false) :
    ¬ Collide n papersTaken o :=
  not_collide_of_defeated_right ⟨weighed, by simp [papersTaken, onOffender], hm, hr⟩

end BihLaw.Findings.Bih4008
