import BihLaw.Defeasible

/-!
# BIH-1981: the minister's decision on admission to the registrars' exam: a rulebook gives an appeal to the Appeals Board (FBiH Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara čl. 6 st. 6) vs without a second-instance body an appeal may be lodged only when a law provides it (FBiH Zakon o upravnom postupku čl. 11 st. 2)

Formalized in MH-1422.

* Rulebook (Službene novine Federacije BiH 83/14, 101/14, 32/17) čl. 6 st. 4: the Federal Minister of the Interior admits or refuses the candidate
  by a decision; st. 6: 'Protiv rješenja iz stava 4. ovog člana može se izjaviti žalba Odboru državne službe za žalbe Federacije Bosne i
  Hercegovine u roku od 15 dana od dana prijema rješenja.'
* Procedure law (ZUP; 2/98, 48/99, 61/22) čl. 11 st. 2: 'Ako nema organa uprave drugog stupnja, žalba protiv prvostepenog rješenja može se izjaviti
  samo kad je to zakonom predviđeno. Tim zakonom odredit će se i organ koji će rješavati po žalbi.'

**The norm that carries the clash.** The candidate cited čl. 222 st. 1, 4 and čl. 224 st. 7 of the ZUP: the appeal against first-instance decisions of
federal bodies is regulated by a federal law, which names the body. They tell the legislature what to regulate (BIH-0017, BIH-1859) and by
themselves forbid a party nothing. Čl. 11 st. 2 does: the appeal 'može se izjaviti samo' when a law provides it. They stay cited because they
show that no administrative body stands above a federal ministry: čl. 224 st. 7 leaves the body to a federal law.

**No law provides this appeal to an outside candidate.** Zakon o matičnim knjigama čl. 71 gives an appeal against decisions of municipal, city and
cantonal bodies and guardianship bodies, decided by the Federal Ministry itself, not against that Ministry's own. Zakon o državnoj službi u Federaciji
Bosne i Hercegovine čl. 65 st. 7 has the Board decide appeals against decisions of the head of a body 'na zahtjev' of the civil servant concerned, the
body where the civil servant works, or the Agency. Zakon o namještenicima čl. 16 gives an employee an appeal against decisions on rights from
employment, čl. 26 a candidate for a job one against the choice made. A person who takes the exam before employment (rulebook čl. 2 st. 3) is none of
these. For civil servants and employees the model grants that those laws may provide the appeal (`apart_if_law_provides`), and nothing is claimed.

**Priority.** A bylaw against a law: not settled. 'Zakonom' in čl. 11 st. 2 does not cover a rulebook. Zakon o matičnim knjigama čl. 10 st. 4 lets
the minister prescribe the procedure of taking the exam; it provides no appeal and names no body. Where no appeal is allowed, an administrative
dispute is open at once (ZUP čl. 222 st. 6), so the candidate is not without protection, but one who follows the rulebook may let the time for the
court pass.
-/

namespace BihLaw.Findings.Bih1981

open BihLaw

/-- Who asks to be admitted to the exam. -/
inductive Candidate where
  /-- not employed in a public body (rulebook čl. 2 st. 3, first case) -/
  | outside
  /-- an employee ('namještenik') -/
  | employee
  | civilServant
  deriving DecidableEq, Repr

/-- A first-instance decision of a federal minister. -/
structure Decision where
  /-- on admission to the registrars' exam (rulebook čl. 6 st. 4) -/
  examAdmission : Bool
  party : Candidate
  deriving Repr

/-- What the party does. -/
structure Conduct where
  /-- lodges an appeal with the Appeals Board of the civil service -/
  appeals : Bool
  deriving Repr

/-- A law provides an appeal to the Board: granted for every civil servant and employee, in favour of the rulebook; for an outside candidate no law
does (the module's text). -/
def LawProvidesAppeal (d : Decision) : Prop := d.party ≠ .outside

/-- Rulebook čl. 6 st. 6 (quoted above). Condition encoded: the minister's decision on admission to the exam (st. 4), whoever the candidate is.
Allowed: an appeal to the Board. -/
def appealByRulebook : Norm Decision Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
        gazette := "Službene novine Federacije BiH 83/14, 101/14, 32/17", article := "čl. 6 st. 6" }
    enacted := 20141018
    scope := fun d => d.examAdmission = true
    deontic := .permission fun _ c => c.appeals = true }

/-- ZUP čl. 11 st. 2 (quoted above). Conditions encoded: a first-instance decision with no administrative body of the second instance; every
situation here, a federal minister's decision (čl. 224 st. 7). Compliant: an appeal is lodged only if a law provides it. -/
def appealOnlyByLaw : Norm Decision Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 11 st. 2" }
    scope := fun _ => True
    deontic := .duty fun d c => c.appeals = true → LawProvidesAppeal d }

/-- The minister refuses a candidate who is not employed in any public body. -/
def witness : Decision := { examAdmission := true, party := .outside }

/-- The witness in words: a person who wants to pass the exam before looking for a registrar's post is refused admission and appeals to the
Appeals Board within 15 days. The rulebook allows the appeal; the procedure law allows it only if a law provides it, and none does. A bylaw against
a law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict appealByRulebook appealOnlyByLaw :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ⟨⟨true⟩, rfl, fun h => h rfl rfl⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where a law provides the appeal nothing collides. -/
theorem apart_if_law_provides (d : Decision) (h : LawProvidesAppeal d) : ¬ Collide appealByRulebook appealOnlyByLaw d :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- ZUP čl. 11 st. 2 under a reading **not** taken: 'zakonom predviđeno' is met by a rulebook issued under a law. -/
def appealByLawOrBylaw : Norm Decision Conduct :=
  { appealOnlyByLaw with deontic := .duty fun d c => c.appeals = true → LawProvidesAppeal d ∨ d.examAdmission = true }

theorem apart_if_bylaw_suffices (d : Decision) : ¬ Collide appealByRulebook appealByLawOrBylaw d :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr ha.1

end BihLaw.Findings.Bih1981
