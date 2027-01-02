import BihLaw.Defeasible

/-!
# BIH-3282 (rejected): group private practice of health workers without an earlier approval (FBiH private practice rulebook čl. 4 st. 2 tač. a vs Zakon o zdravstvenoj zaštiti čl. 169 st. 1)

Formalized in MH-3120.

Rulebook (104/13, 16/14, 66/15, 1/26; čl. 4 and 59 as replaced by 66/15):
* čl. 4 st. 2: 'Izuzetno od stava (1) ovog člana, grupnu privatnu praksu može obavljati više zdravstvenih radnika: a) koji nemaju odobrenje za obavljanje
  privatne prakse, a koji se udružuju radi osnivanja grupne privatne prakse, ili b) …' (one of them has an approval, the other has none).
* čl. 59 st. 3: they enclose 'dokumentacija iz člana 58. stav 2. tač. 1.-21.', all that one practitioner must show, and the partnership contract.
* čl. 61 st. 1: on that application 'Ministarstvo donosi rješenje kojim se utvrđuje ispunjenost uvjeta prostora, opreme i kadra za obavljanje privatne
  prakse odnosno grupne privatne prakse' or refuses it.

Law (46/10, 75/13):
* čl. 165 st. 1: the minister 'rješenjem utvrđuje ispunjenost uslova za obavljanje privatne prakse iz čl. 162. i 164.'; čl. 166: 'Zdravstveni radnik ne
  može početi da radi u privatnoj praksi, dok nadležni kantonalni ministar rješenjem ne utvrdi da su ispunjeni uslovi za početak rada.'
* čl. 169 st. 1: 'Više zdravstvenih radnika koji obavljuju privatnu praksu, mogu se udružiti u grupnu privatnu praksu.' St. 2: 'Uslove za grupnu privatnu
  praksu pravilnikom utvrđuje federalni ministar.'

**Why it is no conflict.** The law forbids to start before a ruling finds the conditions met. It does not say that each member needs a ruling of an
earlier date, or must have practised alone first. Under the rulebook the members start only after the ruling of čl. 61, which rests on the same
documents for each; from then on they carry on private practice, in the group, as čl. 169 st. 1 describes its members. So what the rulebook allows, the law
does not forbid (`not_genuine`). This is an inference from čl. 165, 166 and 169, not a clause: on the reading that čl. 169 st. 1 asks for a private
practice that existed before the group, the pair is a genuine conflict (`conflict_if_prior_practice`).
-/

namespace BihLaw.Findings.Bih3282

open BihLaw

/-- Several health workers who want to found a group private practice. -/
structure Group where
  /-- each of them already had an approved private practice -/
  earlierApproval : Bool
  /-- the documents of rulebook čl. 58 st. 2 for each, and the partnership contract, are filed (čl. 59 st. 3) -/
  documentsFiled : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- practising together after the ruling that the conditions are met (rulebook čl. 61) -/
  | jointAfterRuling
  /-- practising together before or without it -/
  | jointWithoutRuling
  | noGroupPractice
  deriving DecidableEq, Repr

/-- Who are the workers 'koji obavljaju privatnu praksu' of law čl. 169 st. 1. -/
inductive Reading where
  /-- whoever practises after a ruling, also if it is the group's own -/
  | byRuling
  /-- only who had a private practice before the group -/
  | priorPractice
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom"
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 4 st. 2 with čl. 59 st. 3 and 61 (quoted above). Conditions: workers without approval, the documents filed. Allows practising together
after the ruling. -/
def groupWithoutApproval : Norm Group Conduct :=
  { source := rulebook "čl. 4 st. 2 tač. a", enacted := 20150905
    scope := fun g => g.earlierApproval = false ∧ g.documentsFiled = true
    deontic := .permission fun _ c => c = .jointAfterRuling }

/-- Law čl. 169 st. 1 with čl. 165 and 166 (quoted above), for every group: no start without the ruling, and on `.priorPractice` only workers who had
a private practice before. -/
def groupOfPractitioners (r : Reading) : Norm Group Conduct :=
  { source := healthLaw "čl. 169 st. 1, čl. 166", enacted := 20100810
    scope := fun _ => True
    deontic := .duty fun g c => c ≠ .jointWithoutRuling ∧
      (c = .jointAfterRuling → r = .priorPractice → g.earlierApproval = true) }

/-- The rejection: what the rulebook allows, the law does not forbid. -/
theorem not_genuine : ¬ GenuineConflict groupWithoutApproval (groupOfPractitioners .byRuling) := by
  intro ⟨_, ⟨_, _, c, hc, hn⟩, _⟩
  refine hn ⟨fun h => ?_, fun _ h => Reading.noConfusion h⟩
  have hc : c = .jointAfterRuling := hc
  rw [hc] at h
  exact Conduct.noConfusion h

/-! ## Control -/

/-- Two doctors without an approval who filed everything. -/
def doctors : Group := { earlierApproval := false, documentsFiled := true }

/-- If čl. 169 st. 1 asks for a private practice from before the group, the conflict is genuine: a rulebook against its law. -/
theorem conflict_if_prior_practice : GenuineConflict groupWithoutApproval (groupOfPractitioners .priorPractice) :=
  ⟨doctors, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    .jointAfterRuling, rfl, fun h => Bool.noConfusion (h.2 rfl rfl)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3282
