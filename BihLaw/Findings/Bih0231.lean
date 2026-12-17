import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0231 (rejected): interrupting the probate over facts provable by a publicly certified document: no interruption for facts provable 'na osnovu javnih ili javno ovjerenih isprava' (Brčko Zakon o nasljeđivanju čl. 243 st. 4) vs interruption over the composition of the estate unless provable 'na osnovu javnih isprava' (čl. 245 st. 1 tač. a, st. 2)

Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 36/17, as adopted; no
amending act known). Formalized in MH-472.

čl. 243 (heading 'Upućivanje na parnicu zbog spora') st. 1: 'Sud će prekinuti ostavinski postupak i uputiti stranke na
parnicu ili postupak pred organom uprave ako su među strankama sporne činjenice od kojih zavisi neko njihovo pravo.'
St. 4: 'Sud neće prekinuti postupak ni u slučaju iz stava 1 ovog člana, ako se radi o činjenicama čije postojanje zakon
pretpostavlja, o činjenicama koje su općepoznate, te ako su sporne činjenice koje može utvrditi na osnovu javnih ili
javno ovjerenih isprava, nego će … donijeti rješenje o nasljeđivanju …'

čl. 245 (heading 'Upućivanje na parnicu zbog spora o sastavu ostavine') st. 1: 'Sud će prekinuti ostavinski postupak i
uputiti stranke na parnici ili upravni postupak ako su između stranaka sporne činjenice: a) od kojih zavisi sastav
ostavine, b) od kojih zavisi predmet legata, c) …' St. 2: 'Sud neće prekinuti postupak u slučaju iz stava 1 ovog
člana, ako su sporne činjenice koje može utvrditi na osnovu javnih isprava nego će … donijeti rješenje o
nasljeđivanju …'

The decision. čl. 243 st. 4 is not a rule of its own: it is the exception of čl. 243 st. 1 ('ni u slučaju iz stava
1'), and the two paragraphs make one rule: interrupt over disputed facts on which a party's right depends, unless the
facts are presumed, notorious or provable by public or publicly certified documents. čl. 245 is the article on
disputes over the composition of the estate (its heading says so), and it writes its own rule with its own document
exception, public documents only. Read on the candidate's literal reading, under which a composition dispute is also
a dispute over 'neko njihovo pravo', čl. 245 governs a strict part of the cases of čl. 243, in one act, rank and legal
order, with no clause on priority: *lex specialis* settles the pair for čl. 245 (`settled`). Two further marks of the
text point the same way: if čl. 243 st. 4 reached composition disputes, čl. 245 st. 2 would add nothing, since every
case it covers would already be one of čl. 243 st. 4 (`st2_redundant_otherwise`); and čl. 244 (legacies and 'drugo
pravo': refer to litigation, do not interrupt) would collide with čl. 243 st. 1 everywhere, which only the same
specialis reading avoids. On the candidate's systematic reading (čl. 243 governs only the inheritance right) the
situations do not overlap at all. Either way the collision is no defect.

Compared paragraph by paragraph, čl. 243 st. 4 against čl. 245 st. 1 tač. a with its exception, the scopes cross and
the collision would be genuine (`literal_genuine`); that comparison treats an exception as a free-standing rule, which
the words 'ni u slučaju iz stava 1' do not allow.

Modelling choices.
* Situation: a probate in which the parties dispute facts, with what depends on them (the inheritance right, a legacy
  or other right in the estate, the composition of the estate, the object of a legacy, a contribution claim of
  čl. 245 st. 1 tač. c) and how the facts can be established (presumed by law, notorious, from public documents, from
  publicly certified documents).
* On the literal reading every one of these topics is 'neko njihovo pravo' of the parties, so čl. 243 st. 1 reaches
  every disputed fact. That is the reading the candidate rests on, and the one under which the pair collides.
* Conduct: the court interrupts and refers to litigation, or decides on the presumption and refers the other party.
-/

namespace BihLaw.Findings.Bih0231

/-- What depends on the disputed facts. -/
inductive Topic where
  /-- The inheritance right, the size of the share, exclusion, renunciation (čl. 243 st. 2). -/
  | inheritanceRight
  /-- A legacy or another right in the estate (čl. 244 st. 1). -/
  | legacyOrOtherRight
  /-- The composition of the estate (čl. 245 st. 1 tač. a). -/
  | composition
  /-- The object of a legacy (čl. 245 st. 1 tač. b). -/
  | legacyObject
  /-- The contribution claim of the surviving spouse or descendants (čl. 245 st. 1 tač. c). -/
  | contribution
  deriving Repr, DecidableEq

/-- A dispute in a probate. -/
structure Dispute where
  /-- The parties dispute facts (not only the application of law, čl. 243 st. 3). -/
  factsDisputed : Bool
  /-- What depends on the disputed facts. -/
  topic : Topic
  /-- The law presumes the facts ('činjenicama čije postojanje zakon pretpostavlja'). -/
  presumed : Bool
  /-- The facts are notorious ('općepoznate'). -/
  notorious : Bool
  /-- The court can establish them from public documents ('na osnovu javnih isprava'). -/
  publicDoc : Bool
  /-- The court can establish them from publicly certified documents ('javno ovjerenih isprava'). -/
  certifiedDoc : Bool
  deriving Repr

/-- What the court does. -/
inductive Step where
  | interrupt
  | decideOnPresumption
  deriving Repr, DecidableEq

def act : String := "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine"

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act, gazette := "Službeni glasnik Brčko distrikta BiH 36/17", article }

/-- The grounds of čl. 243 st. 4: presumed, notorious, or provable from public or publicly certified documents. -/
def st4Grounds (d : Dispute) : Bool := d.presumed || d.notorious || d.publicDoc || d.certifiedDoc

/-- The cases of čl. 245 st. 1. -/
def art245Topic (d : Dispute) : Prop :=
  d.topic = .composition ∨ d.topic = .legacyObject ∨ d.topic = .contribution

/-- čl. 245 st. 2: "Sud neće prekinuti postupak u slučaju iz stava 1 ovog člana, ako su sporne činjenice koje može
utvrditi na osnovu javnih isprava …" -/
def publicDocException : Exception Dispute := { source := src "čl. 245 st. 2", holds := fun d => d.publicDoc = true }

/-- čl. 245 st. 1: "Sud će prekinuti ostavinski postupak i uputiti stranke na parnici ili upravni postupak ako su
između stranaka sporne činjenice: a) od kojih zavisi sastav ostavine, b) od kojih zavisi predmet legata, c) …"

Conditions encoded: disputed facts on which the composition of the estate, the object of a legacy or the contribution
claim depends. Exception: st. 2 (public documents). Compliant: interrupting. -/
def art245 : Norm Dispute Step :=
  { source := src "čl. 245 st. 1"
    scope := fun d => d.factsDisputed = true ∧ art245Topic d
    exceptions := [publicDocException]
    deontic := .duty fun _ c => c = .interrupt }

/-- čl. 243 st. 1 with st. 4, one rule: "Sud će prekinuti ostavinski postupak … ako su među strankama sporne
činjenice od kojih zavisi neko njihovo pravo." / "Sud neće prekinuti postupak ni u slučaju iz stava 1 ovog člana, ako
se radi o činjenicama čije postojanje zakon pretpostavlja, o činjenicama koje su općepoznate, te ako su sporne
činjenice koje može utvrditi na osnovu javnih ili javno ovjerenih isprava, nego će … donijeti rješenje …"

Conditions encoded: disputed facts on which a right of the parties depends (every topic, on the literal reading).
Compliant: deciding on the presumption where a ground of st. 4 holds, interrupting otherwise. -/
def art243 : Norm Dispute Step :=
  { source := src "čl. 243 st. 1, st. 4"
    scope := fun d => d.factsDisputed = true
    deontic := .duty fun d c => c = if st4Grounds d then .decideOnPresumption else .interrupt }

/-- Witness: heir A says a car belongs to the estate; heir B says the deceased sold it to him and shows a sale contract
with certified signatures, a publicly certified private document, not a public one. -/
def witness : Dispute :=
  { factsDisputed := true, topic := .composition, presumed := false, notorious := false, publicDoc := false,
    certifiedDoc := true }

theorem art245_applies : art245.applies witness := by
  refine ⟨⟨rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [art245, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [publicDocException, witness]

/-- On the candidate's reading the court cannot honour both in the witness: čl. 243 has it decide on the presumption
that the certified contract is true, čl. 245 has it interrupt. -/
theorem collide : Collide art245 art243 witness :=
  ⟨art245_applies, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨h1, h2⟩ => by subst h1; simp [st4Grounds, witness] at h2⟩

/-- A dispute over the inheritance right falls under čl. 243 and not čl. 245. -/
def heirshipDispute : Dispute := { witness with topic := .inheritanceRight }

theorem art245_moreSpecific : MoreSpecific art245 art243 :=
  ⟨fun _ h => h.1,
    ⟨heirshipDispute, rfl, fun h => by
      rcases h.2 with h | h | h <;> exact Topic.noConfusion h⟩⟩

/-- *Lex specialis* settles the pair: čl. 245, the article on composition disputes with its own document exception,
governs a strict part of the cases of čl. 243 in the same act, and neither article has a clause on priority. The
rejection names this theorem. -/
theorem settled : Settled art245 art243 :=
  settled_specialis_within_act rfl rfl rfl art245_moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the collision is not genuine, in the witness or anywhere. -/
theorem not_genuine : ∀ d, ¬ GenuineConflictAt art245 art243 d :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-! ### The paragraph-by-paragraph comparison -/

/-- čl. 243 st. 4 read as a rule of its own: disputed facts on which a right depends (every topic) that are presumed,
notorious or provable from public or publicly certified documents; compliant: deciding on the presumption. -/
def art243st4 : Norm Dispute Step :=
  { source := src "čl. 243 st. 4"
    scope := fun d => d.factsDisputed = true ∧ st4Grounds d = true
    deontic := .duty fun _ c => c = .decideOnPresumption }

/-- If čl. 243 st. 4 reached the cases of čl. 245 st. 1, every case of čl. 245 st. 2 would already be one of čl. 243
st. 4: st. 2 would add nothing. -/
theorem st2_redundant_otherwise (d : Dispute) (h : art245.scope d) (hp : publicDocException.holds d) :
    art243st4.scope d := by
  refine ⟨h.1, ?_⟩
  have hp' : d.publicDoc = true := hp
  simp [st4Grounds, hp']

theorem literal_collides : Collide art245 art243st4 witness :=
  ⟨art245_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by subst h1; exact Step.noConfusion h2⟩

/-- A composition dispute with no document falls under čl. 245 st. 1 and not st. 4 of čl. 243. -/
def bareComposition : Dispute := { witness with certifiedDoc := false }

/-- Read paragraph by paragraph the scopes cross and the collision would be genuine; the rejection rests on reading
čl. 243 st. 4 as the exception of st. 1 it says it is. -/
theorem literal_genuine : GenuineConflict art245 art243st4 :=
  ⟨witness, literal_collides,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := bareComposition) ⟨rfl, Or.inl rfl⟩ (fun h => by
        have h2 := h.2
        simp [st4Grounds, bareComposition, witness] at h2))
      (not_moreSpecific_of (t := heirshipDispute) ⟨rfl, rfl⟩ (fun h => by
        rcases h.2 with h | h | h <;> exact Topic.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0231
