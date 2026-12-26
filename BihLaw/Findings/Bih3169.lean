import BihLaw.Defeasible

/-!
# BIH-3169: misdemeanour of discrimination by failing to make a reasonable accommodation, the accused bears the burden of proof (state Zakon o zabrani diskriminacije čl. 15 st. 3, 8) vs presumed innocent until guilt is proved (European Convention čl. 6 st. 2)

Formalized in MH-2190. The result rests on one reading of čl. 15 st. 8 (`Reading`) and on one open term. The other reading is at least as good; the finding stays a candidate for that reason.

**The discrimination law** ("ZZD", 59/09, 66/16), čl. 15, in part rewritten by 66/16:
* st. 1: 'Kada lice ili grupa lica u svim postupcima predviđenim ovim zakonom, na osnovu njima raspoloživih dokaza, učine vjerovatnim da je došlo do diskriminacije, teret dokazivanja da nije došlo
  do diskriminacije leži na suprotnoj strani.'
* st. 3: 'U slučajevima kada lice smatra da je snosilo posljedice diskriminacije zbog propuštanja razumnog prilagođavanja, teret dokazivanja leži na protivnoj strani.'
* st. 8: 'Odredba stava (1) ovog člana ne primjenjuje se u prekršajnim i krivičnim postupcima.'

**Does st. 3 reach misdemeanour proceedings?**
* *Yes* (`.literal`): st. 8 takes out st. 1 and no other paragraph, and 66/16, which rewrote parts of čl. 15, left it so. The words 'protivna strana' fit such proceedings where the injured person is
  a party: in Republika Srpska the injured person who filed the request is one (Zakon o prekršajima RS čl. 120 st. 1 item 3, čl. 121 st. 2), and the courts of the entities try state misdemeanours by
  their own procedure (state Zakon o prekršajima čl. 8 st. 1).
* *No* (`.caseOfSt1`): st. 3 is a case of the shift of st. 1, made easier. If the burden may not shift in misdemeanour proceedings even when discrimination was made probable, it may the less when a person
  only believes it. The ZZD wants to be in line with the Constitution and human rights standards (čl. 1 st. 2). The entity laws put the burden on whoever filed the request (FBiH Zakon o prekršajima
  čl. 69 st. 2; RS čl. 164 st. 7). Then nothing collides (`no_collision_if_case_of_st1`).

**The Convention** (Bosnian translation of the Council of Europe), čl. 6 st. 2: 'Svako ko je optužen za krivično djelo smatra se nevinim dok se njegova krivica po zakonu ne dokaže.' That it reaches misdemeanours
is the European Court's reading (`docs/method/conflicts.md`, "The milder later law and misdemeanours"). **Open term** 'po zakonu': the Court allows some presumptions against an accused within reasonable limits; whether
guilt that only a rule on the burden of proof establishes is guilt proved 'po zakonu' is for the courts. The theorem supposes that here it is not. No judgment on this point was read in this session.

**Priority.** The Constitution of BiH čl. II st. 2 gives the Convention priority over all other law ('Ovi akti imaju prioritet nad svim ostalim zakonima'). *Superior* decides which rule to apply and does not cure the lower one.
The later and special ZZD does not displace the Convention, nor does its clause of čl. 24 st. 1.

**The state Zakon o prekršajima** čl. 5 st. 1 tač. a says the same as the Convention ('se smatraju nevinim dok se ne dokaže njihova odgovornost u skladu sa zakonom'). It is an equal law, earlier and general, so on the
literal reading the ZZD would prevail over it (`settled_over_misdemeanour_law`). The finding is about the Convention.
-/

namespace BihLaw.Findings.Bih3169

/-- A misdemeanour trial for discrimination (ZZD čl. 19). -/
structure Trial where
  /-- the charge is that a reasonable accommodation was not made, and the injured person holds that they suffered from it -/
  accommodationOmitted : Bool
  /-- the evidence shows that the accused did discriminate -/
  proved : Bool
  /-- the evidence shows that the accused did not discriminate -/
  disproved : Bool
  deriving Repr

/-- Whether the court holds the accused responsible. -/
abbrev Responsible := Bool

/-- What ZZD čl. 15 st. 8 leaves of st. 3 in misdemeanour proceedings. -/
inductive Reading where
  /-- st. 8 names st. 1 only, so st. 3 applies -/
  | literal
  /-- st. 3 is a case of st. 1 and falls with it -/
  | caseOfSt1
  deriving Repr, DecidableEq

def zzdSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article := "čl. 6 st. 2" }

def zpSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 5 st. 1 tač. a" }

/-- Guilt that rests on the rule on the burden of proof alone counts as proved 'po zakonu'. -/
def byLaw : OpenTerm Trial :=
  { term := "po zakonu", source := conventionSource, decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text does not say which presumptions against an accused are still proof according to law" }

/-- ZZD čl. 15 st. 3 (quoted above). Conditions: the charge is an omitted accommodation; the literal reading of st. 8. Compliant: what the accused did not disprove is held against the accused. -/
def burdenOnAccused (r : Reading) : Norm Trial Responsible :=
  { source := zzdSource "čl. 15 st. 3 i 8"
    enacted := 20160914
    scope := fun s => s.accommodationOmitted = true ∧ r = .literal
    overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije"
    deontic := .duty fun s c => s.disproved = false → c = true }

/-- Convention čl. 6 st. 2 (quoted above). Conditions: a charge, which every trial has. Exception: guilt established 'po zakonu' by the rule on the burden. Compliant: nobody is held responsible without proof.
Priority over other laws: Constitution of BiH čl. II st. 2. The Convention applies in BiH since the Constitution (14. 12. 1995). -/
def innocence : Norm Trial Responsible :=
  { source := conventionSource
    enacted := 19951214
    scope := fun _ => True
    exceptions := [{ source := conventionSource, holds := fun s => byLaw.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => s.proved = false → c = false }

/-- Balanced evidence: neither side has proved its case. -/
def witness : Trial := ⟨true, false, false⟩

theorem collide (h : ¬ byLaw.Holds witness) : Collide (burdenOnAccused .literal) innocence witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨trivial, ?_⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact h
  · intro c hc
    exact Bool.noConfusion ((hc.1 rfl).symm.trans (hc.2 rfl))

theorem convention_superior (r : Reading) : PrevailsBy .superior innocence (burdenOnAccused r) :=
  ⟨Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩

/-- The witness in words: an employer is tried because it did not adapt a workplace for an employee with a disability. The evidence on whether an adaptation was refused is evenly balanced. On the literal reading ZZD
čl. 15 st. 3 has the employer bear the doubt, so it is held responsible; the Convention has it presumed innocent, so it is not. The ZZD is later, special and has a clause; the Convention ranks higher. -/
theorem conflict (h : ¬ byLaw.Holds witness) : GenuineConflict (burdenOnAccused .literal) innocence := by
  refine ⟨witness, collide h, fun hs => hs.2 .superior (convention_superior .literal), fun hs => hs.2 .posterior ?_⟩
  exact ⟨rfl, rfl, by decide, by decide, by decide⟩

/-! ## Controls -/

/-- If st. 3 falls with st. 1, nothing collides. -/
theorem no_collision_if_case_of_st1 (s : Trial) : ¬ Collide (burdenOnAccused .caseOfSt1) innocence s :=
  fun h => Reading.noConfusion h.1.1.2

/-- If guilt established by the burden of proof is guilt proved 'po zakonu', nothing collides. -/
theorem no_collision_if_by_law (r : Reading) (s : Trial) (h : byLaw.Holds s) : ¬ Collide (burdenOnAccused r) innocence s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- State Zakon o prekršajima čl. 5 st. 1 tač. a (quoted above), in force since 12. 6. 2007. -/
def misdemeanourLaw : Norm Trial Responsible :=
  { source := zpSource
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun s c => s.proved = false → c = false }

theorem settled_over_misdemeanour_law : Settled (burdenOnAccused .literal) misdemeanourLaw := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact not_moreSpecific_of (a := misdemeanourLaw) (b := burdenOnAccused .literal) (t := ⟨false, false, false⟩) trivial (fun h => Bool.noConfusion h.1) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

end BihLaw.Findings.Bih3169
