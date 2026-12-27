import BihLaw.Defeasible

/-!
# BIH-3367: the accused who misses the hearing is declared liable because of the absence (FBiH Zakon o prekršajima čl. 78) vs presumed innocent until guilt is proved (European Convention čl. 6 st. 2)

Formalized in MH-2371. The result rests on one open term of the Convention ('po zakonu') and on one reading of čl. 78 (`Reading`).

**The misdemeanour law** ("ZP", 63/14, 19/25):
* čl. 78: 'Ako okrivljeni ne pristupi na usmeni pretres zakazan na osnovu zahtjeva za pokretanje prekršajnog postupka, sud će donijeti rješenje kojim će okrivljenog oglasiti odgovornim zbog propuštanja. Sud će
  utvrditi odgovarajuću sankciju na osnovu dokaza podnesenih od ovlaštenog organa.'
* čl. 66 tač. 2: the absent accused 'smatrat će se da je prihvatio odgovornost propuštanjem da se pojavi', and the court decides 'u skladu sa članom 78'.
* čl. 72 st. 2: a decision (1) ends the proceedings, (2) finds the accused 'odgovoran zbog propuštanja' or (3) declares them 'odgovornim za prekršaj'; st. 3: in both the second and the third case a sanction is imposed.
* čl. 76: the court ends the proceedings when it is established that … tač. 11 'nije dokazano da je okrivljeni počinio prekršaj'. Čl. 79 makes the absence of every ground of čl. 76 a condition of the third decision.
* čl. 65 st. 3 tač. 1: the summons states the consequences of not coming.

**Does čl. 76 tač. 11 stop čl. 78?**
* *No* (`.special`), the reading of the theorem: čl. 72 st. 2 keeps liability by default apart from liability for the misdemeanour, čl. 79 asks for the grounds of čl. 76 for the latter only, and čl. 78 uses the evidence for the
  sanction alone. If the court had to find the misdemeanour proved, 'zbog propuštanja' would do nothing.
* *Yes* (`.withArticle76`): čl. 76 speaks of every case, čl. 5 tač. 1 and čl. 69 st. 2 repeat the presumption and the burden on the authority. Then nothing collides (`no_collision_with_article76`).
The other grounds of čl. 76 (no jurisdiction, limitation, immunity, death …) stop čl. 78 on either reading and are an exception here.

**The authority does not come either** (added in the cross-check, MH-2489): čl. 67 st. 2 and 3 have the court end proceedings begun by a request when the authority's representative does not come ('sud će donijeti odluku o obustavljanju
postupka'), whether or not the accused does. This is an exception of čl. 78 (`no_collision_if_authority_absent`).

**The Convention** (Bosnian translation of the Council of Europe), čl. 6 st. 2: 'Svako ko je optužen za krivično djelo smatra se nevinim dok se njegova krivica po zakonu ne dokaže.' That it reaches misdemeanours is the European
Court's reading (`docs/method/conflicts.md`, "The milder later law and misdemeanours"). **Open term** 'po zakonu': an accused may give up guarantees of a fair trial by conduct, if that is unequivocal and they could foresee
the consequences (the Court's Guide on Article 6, criminal limb, §§ 10, 11, 311), and presumptions against an accused are not forbidden as such (§ 416). No judgment read says whether silence after a proper summons
can stand in for the proof of guilt. The theorem supposes that here it does not.

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' So the Convention is applied
(`convention_prevails`); that names the norm to apply and does not cure the law of the Federation. No date is given: between two legal orders *lex posterior* never applies.

**Čl. 66 tač. 1 and čl. 67 st. 3, its first case** (the misdemeanour order becomes final when the accused, who asked for a court, does not come) are left out: no court declares anybody liable there, and the absence may be read as giving up the request
for a court, after which the order stands as if nobody had asked (čl. 58).
-/

namespace BihLaw.Findings.Bih3367

/-- A misdemeanour case before the court on the day of the hearing. -/
structure Case where
  /-- the proceedings began with the authority's request, not with a misdemeanour order -/
  byRequest : Bool
  /-- the accused was properly summoned and warned of the consequences of not coming (čl. 65 st. 3) -/
  summoned : Bool
  /-- the accused did not come -/
  absent : Bool
  /-- the authority's representative came (čl. 67) -/
  authorityPresent : Bool
  /-- a ground of čl. 76 other than tač. 11 exists -/
  otherGroundToEnd : Bool
  /-- the evidence shows that the accused committed the misdemeanour -/
  proved : Bool
  deriving Repr

/-- The three decisions of čl. 72 st. 2. -/
inductive Decision where
  | ended
  | liableByDefault
  | liableForMisdemeanour
  deriving Repr, DecidableEq

/-- Whether čl. 76 tač. 11 ('nije dokazano') also stops čl. 78. -/
inductive Reading where
  | special
  | withArticle76
  deriving Repr, DecidableEq

def zpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- Guilt taken from the absence of a warned accused counts as proved 'po zakonu'. -/
def byLaw : OpenTerm Case :=
  { term := "po zakonu", source := conventionSource "čl. 6 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text does not say whether a law may let the absence of the accused stand in for the proof of guilt" }

/-- ZP čl. 78 with čl. 66 tač. 2 (quoted above). Conditions: a hearing fixed on a request, a proper summons, the accused absent. Exceptions: čl. 67 st. 2, 3 and čl. 76. Compliant: liability by default is declared. -/
def liabilityByDefault (r : Reading) : Norm Case Decision :=
  { source := zpSource "čl. 78"
    scope := fun s => s.byRequest = true ∧ s.summoned = true ∧ s.absent = true
    exceptions := [{ source := zpSource "čl. 76 tač. 1–10, 12", holds := fun s => s.otherGroundToEnd = true },
      { source := zpSource "čl. 76 tač. 11", holds := fun s => r = .withArticle76 ∧ s.proved = false },
      { source := zpSource "čl. 67 st. 2, 3", holds := fun s => s.authorityPresent = false }]
    deontic := .duty fun _ c => c = .liableByDefault }

/-- Convention čl. 6 st. 2 (quoted above). Condition: a charge, which every case has. Exception: guilt taken from the absence is proved 'po zakonu'. Compliant: without proof neither decision that carries a sanction
(čl. 72 st. 3) is made. -/
def innocence : Norm Case Decision :=
  { source := conventionSource "čl. 6 st. 2"
    scope := fun _ => True
    exceptions := [{ source := conventionSource "čl. 6 st. 2", holds := fun s => byLaw.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => s.proved = false → c = .ended }

/-- Summoned and warned, absent, the authority present, no other ground to end the case; the evidence does not show the misdemeanour. -/
def witness : Case := ⟨true, true, true, true, false, false⟩

theorem default_applies : (liabilityByDefault .special).applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · subst h; exact fun h => Bool.noConfusion h
  · rcases List.mem_cons.1 h with h | h
    · subst h; exact fun h => Reading.noConfusion h.1
    · cases List.mem_singleton.1 h; exact fun h => Bool.noConfusion h

theorem innocence_applies (h : ¬ byLaw.Holds witness) : innocence.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  exact h

/-- The witness in words: a person accused by a request of the inspectorate is properly summoned, is warned and does not come; the inspector does. The papers the inspectorate sent do not show that the person committed the misdemeanour.
ZP čl. 78 orders the court to declare them liable because of the absence, with a sanction; the Convention has them held innocent, so the case must end. -/
theorem conflict (h : ¬ byLaw.Holds witness) : GenuineConflict (liabilityByDefault .special) innocence := by
  refine ⟨witness, ⟨default_applies, innocence_applies h, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c hc
  exact Decision.noConfusion (hc.1.symm.trans (hc.2 rfl))

/-- The Convention is the norm to apply in the witness situation. -/
theorem convention_prevails (h : ¬ byLaw.Holds witness) : Prevails innocence (liabilityByDefault .special) witness := by
  refine ⟨innocence_applies h, default_applies, ⟨.superior, Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls -/

/-- If čl. 76 tač. 11 also stops čl. 78, nothing collides. -/
theorem no_collision_with_article76 (s : Case) : ¬ Collide (liabilityByDefault .withArticle76) innocence s := by
  intro h
  cases hp : s.proved with
  | false => exact h.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons.2 (Or.inl rfl))) ⟨rfl, hp⟩
  | true => exact h.2.2 .liableByDefault ⟨rfl, fun hn => Bool.noConfusion (hn.symm.trans hp)⟩

/-- When the authority's representative does not come either, čl. 67 ends the case and nothing collides. -/
theorem no_collision_if_authority_absent (r : Reading) (s : Case) (h : s.authorityPresent = false) : ¬ Collide (liabilityByDefault r) innocence s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)), h⟩

/-- If guilt taken from the absence is guilt proved 'po zakonu', nothing collides. -/
theorem no_collision_if_by_law (r : Reading) (s : Case) (h : byLaw.Holds s) : ¬ Collide (liabilityByDefault r) innocence s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Where the evidence shows the misdemeanour, both norms can be honoured. -/
theorem no_collision_if_proved (r : Reading) (s : Case) (h : s.proved = true) : ¬ Collide (liabilityByDefault r) innocence s :=
  fun hc => hc.2.2 .liableByDefault ⟨rfl, fun hn => Bool.noConfusion (hn.symm.trans h)⟩

end BihLaw.Findings.Bih3367
