import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0041, cross-check (MH-275)

Second formalization, written without reading `BihLaw.Findings.Bih0041` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text of the act in
`corpus/rs/zakon-o-opstem-upravnom-postupku/articles.jsonl`.

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 (ispravka), 50/10, 66/18; amendments applied by hand, see the corpus meta). None of the
three paragraphs below was changed by 87/07, 50/10 or 66/18. Glava V (Dostavljanje):

* čl. 73 st. 2 (section "2. Posredno dostavljanje"): "Ako se prebivalište, odnosno boravište lica
  kome se pismeno dostavlja, ne može utvrditi, organ koji je izdao pismeno postaviće tom licu
  privremenog zastupnika u smislu člana 43. ovog zakona i njemu će dostaviti pismeno."
* čl. 84 st. 1-3 (section "4. Posebni slučajevi dostavljanja", "g) Promena prebivališta, odnosno
  boravišta ili sedišta"): "Kad stranka ili njen zakonski zastupnik u toku postupka promeni svoje
  prebivalište, odnosno boravište ili sedište, dužni su da o tome odmah obaveste organ." / "Ako
  oni to ne učine, a dostavljač ne sazna kuda su se odselili, organ će odrediti da se sva naredna
  dostavljanja u postupku za tu stranku vrše isticanjem pismena na oglasnu tablu organa." /
  "Dostavljanje se smatra izvršenim po isteku osam dana od dana isticanja pismena na oglasnu tablu
  organa."

Read with: čl. 38 (stranka), čl. 43 (privremeni zastupnik: st. 1 "ako neku radnju treba preduzeti
protiv lica čije je prebivalište, odnosno boravište nepoznato, a koje nema punomoćnika, organ će
postaviti takvoj stranci privremenog zastupnika ako to traži hitnost predmeta, a postupak se mora
sprovesti"; st. 4 his role), čl. 69 st. 3 (the body serving determines the manner of service),
čl. 75 st. 3, 76, 77 (service on a legal representative or proxy counts as service on the party),
čl. 84 st. 4 (a proxy who moves). No article of the act says which of čl. 73 st. 2 and čl. 84 st. 2
gives way; čl. 2 and 3 concern special laws, not provisions of this act.

**The collision.** A party acting alone in the procedure moves during it without telling the body;
at the old address the server does not learn where it went, and the body cannot establish its new
residence. For the next document to be served on it, čl. 84 st. 2 requires the body to serve by
posting on its notice board (deemed served after eight days, st. 3), and čl. 73 st. 2 requires it
to appoint a temporary representative and serve the document on him. "Sva naredna dostavljanja …
vrše isticanjem" fixes the manner of every later service for that party; service on a temporary
representative is another manner. One manner per service, so no conduct honours both (`conflict`).

**Readings that change the result** (both proved below, so the comparison can say which the first
module took):

* `ne može utvrditi` in čl. 73 st. 2 is read in `conflict` as: the body cannot establish the
  residence (after whatever inquiry it can make), a condition apart from what the server learned at
  the old address. Then neither article's conditions contain the other's, so *lex specialis* (as
  `MoreSpecific` defines it) does not apply and, both being in one act, nothing settles the
  collision. If instead it means the server's own finding at the address (as čl. 73 st. 1 "Ako se
  utvrdi da je lice … odsutno" is the server's finding), every čl. 84 st. 2 case falls under čl. 73
  st. 2, čl. 84 st. 2 is strictly narrower, and it is settled over čl. 73 st. 2
  (`settled_if_server_finding`). The section title "Posebni slučajevi dostavljanja" points the
  same way, but a title is not a priority clause.
* "u smislu člana 43" is read in `conflict` as naming the institution of čl. 43 (the representative
  and his role), not as importing its conditions. If it imports "ako to traži hitnost predmeta, a
  postupak se mora sprovesti", the conflict remains wherever the body finds the matter urgent
  (`conflict_if_urgency_required`, an `OpenTerm` the theorem takes as determined in the witness
  and in one case outside čl. 84 st. 2). The other čl. 43 condition, "koje nema
  punomoćnika", holds in the situation type for every case modelled.
-/

namespace BihLaw.Findings.Bih0041CrossCheck

open BihLaw

/-- A document to be served, in a pending administrative procedure conducted under this act, on a
party (čl. 38) that acts alone: it has no legal representative, punomoćnik or punomoćnik za primanje
pismena (with one, service goes to him, čl. 75 st. 3, 76, 77, and čl. 84 st. 4 governs his move).
That restriction is fixed in the type and shared by both norms.

* `movedDuringProcedure`: the party changed its prebivalište, odnosno boravište (or sedište) in the
  course of the procedure (čl. 84 st. 1).
* `notifiedBody`: it told the body (čl. 84 st. 1-2, "Ako oni to ne učine").
* `serverLearnedWhere`: the server found out where it moved (čl. 84 st. 2, "a dostavljač ne sazna
  kuda su se odselili").
* `residenceEstablishable`: the body can establish the party's prebivalište or boravište (čl. 73
  st. 2, "ne može utvrditi", read as the body's determination).
* `subsequent`: the document is served after the failed service at the old address ("sva naredna
  dostavljanja", čl. 84 st. 2). -/
structure Service where
  movedDuringProcedure : Bool
  notifiedBody : Bool
  serverLearnedWhere : Bool
  residenceEstablishable : Bool
  subsequent : Bool
  deriving Repr, DecidableEq

/-- How the body serves the document. -/
inductive Manner where
  /-- isticanje pismena na oglasnu tablu organa (čl. 84 st. 2) -/
  | noticeBoard
  /-- postavljanje privremenog zastupnika and service on him (čl. 73 st. 2) -/
  | temporaryRepresentative
  /-- any other manner (čl. 69-74, 82, 83) -/
  | other
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- čl. 84 st. 2-3. Conditions: the party moved "u toku postupka" (st. 1), did not inform the body
("Ako oni to ne učine"), the server did not learn where ("a dostavljač ne sazna kuda su se
odselili"), and the document is one of "sva naredna dostavljanja u postupku za tu stranku". Duty:
"organ će odrediti da se … vrše isticanjem pismena na oglasnu tablu organa" (deemed served "po
isteku osam dana", st. 3). -/
def posting : Norm Service Manner :=
  { source := src "čl. 84 st. 2-3",
    scope := fun s => s.movedDuringProcedure = true ∧ s.notifiedBody = false ∧
      s.serverLearnedWhere = false ∧ s.subsequent = true,
    deontic := .duty fun _ c => c = .noticeBoard }

/-- čl. 73 st. 2. Condition: "Ako se prebivalište, odnosno boravište lica kome se pismeno
dostavlja, ne može utvrditi" (read as the body's determination). Duty: "organ koji je izdao
pismeno postaviće tom licu privremenog zastupnika u smislu člana 43. ovog zakona i njemu će
dostaviti pismeno." -/
def representative : Norm Service Manner :=
  { source := src "čl. 73 st. 2",
    scope := fun s => s.residenceEstablishable = false,
    deontic := .duty fun _ c => c = .temporaryRepresentative }

/-- Neither norm's conditions contain the other's: a party who moved without notice and whom the
server could not trace may still be found by the body; a person whose residence was never known
did not move during the procedure. -/
theorem neither_more_specific :
    ¬ MoreSpecific posting representative ∧ ¬ MoreSpecific representative posting := by
  constructor
  · intro ⟨h, _⟩
    have := h ⟨true, false, false, true, true⟩ ⟨rfl, rfl, rfl, rfl⟩
    simp [representative] at this
  · intro ⟨h, _⟩
    have := h ⟨false, false, false, false, true⟩ rfl
    simp [posting] at this

/-- No rule settles one of two norms of this act over the other when neither is more specific:
posterior does not order provisions of one act, superior needs different ranks and does not
reconcile, and neither article has a priority clause. -/
theorem unsettled {a b : Norm Service Manner}
    (hord : SameOrder a b) (hact : a.source.act = b.source.act)
    (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm Service Manner}, SameOrder x y → x.source.act = y.source.act →
      ¬ MoreSpecific x y → (∀ src, ¬ x.overrides src) → (∀ src, ¬ y.yields src) →
      ¬ Settled x y := by
    intro x y _ hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hord hact hab hoa hyb, key (Eq.symm hord) (Eq.symm hact) hba hob hya⟩

/-- The witness: a party acting alone moves during the procedure without telling the body; the
server finds nobody at the old address who knows where it went, and the body cannot establish its
new residence. The next document is to be served on it. čl. 84 st. 2 applies (moved, no notice,
server did not learn where, a later service) and requires posting on the notice board; čl. 73
st. 2 applies (residence cannot be established) and requires a temporary representative to be
appointed and served. One manner of service cannot be both, and with neither norm more specific,
both in one act and neither yielding, no priority rule settles it. -/
def witness : Service :=
  { movedDuringProcedure := true, notifiedBody := false, serverLearnedWhere := false,
    residenceEstablishable := false, subsequent := true }

theorem conflict : GenuineConflict posting representative :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      fun c h => by
        have h₁ : c = Manner.noticeBoard := h.1
        have h₂ : c = Manner.temporaryRepresentative := h.2
        rw [h₁] at h₂
        cases h₂⟩,
    unsettled rfl rfl neither_more_specific.1 neither_more_specific.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Reading "u smislu člana 43" as importing its conditions -/

/-- čl. 43 st. 1: "ako to traži hitnost predmeta, a postupak se mora sprovesti". Whether a matter is
urgent and the procedure must be carried out is for the body to judge; the act gives no criteria. -/
def urgency : OpenTerm Service :=
  { term := "ako to traži hitnost predmeta, a postupak se mora sprovesti",
    source := src "čl. 43 st. 1",
    decidedBy := "the body conducting the procedure (organ koji vodi postupak)",
    why := "the act gives no criteria for urgency or for when a procedure must be carried out" }

/-- čl. 73 st. 2 read with the conditions of čl. 43 st. 1 (the representative is appointed only
where urgency requires it). "koje nema punomoćnika" holds for every case of `Service`. -/
def representativeIfUrgent : Norm Service Manner :=
  { representative with scope := fun s => s.residenceEstablishable = false ∧ urgency.Holds s }

/-- A person whose residence cannot be established and who never moved during the procedure (for
example, never resident at a known address): a case of čl. 73 st. 2 and not of čl. 84 st. 2. -/
def neverMoved : Service :=
  { movedDuringProcedure := false, notifiedBody := false, serverLearnedWhere := false,
    residenceEstablishable := false, subsequent := true }

/-- Under that reading the conflict remains wherever the body finds the matter urgent in the
witness. `Holds` being opaque, that neither norm is then more specific needs urgency also in one
case outside čl. 84 st. 2 (`neverMoved`); urgency concerns the matter, not whether the party
moved, so the body that finds the one urgent can find the other so. Without it, čl. 73 st. 2 could
be narrower than čl. 84 st. 2 only if urgency held in no case but those of čl. 84 st. 2. -/
theorem conflict_if_urgency_required (h : Determined [urgency] witness)
    (h' : Determined [urgency] neverMoved) :
    GenuineConflict posting representativeIfUrgent := by
  have hu : urgency.Holds witness := h urgency (List.Mem.head _)
  have hv : urgency.Holds neverMoved := h' urgency (List.Mem.head _)
  refine ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, hu⟩,
      fun c h => by
        have h₁ : c = Manner.noticeBoard := h.1
        have h₂ : c = Manner.temporaryRepresentative := h.2
        rw [h₁] at h₂
        cases h₂⟩,
    unsettled rfl rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro ⟨hsub, _⟩
    have := (hsub ⟨true, false, false, true, true⟩ ⟨rfl, rfl, rfl, rfl⟩).1
    simp at this
  · intro ⟨hsub, _⟩
    have := hsub neverMoved ⟨rfl, hv⟩
    simp [posting, neverMoved] at this

/-! ## Reading "ne može utvrditi" as the server's finding -/

/-- čl. 73 st. 2 with "ne može utvrditi" read as: at the address, the server cannot find out where
the addressee lives. Every case of čl. 84 st. 2 is then a case of čl. 73 st. 2. -/
def representativeServerFinding : Norm Service Manner :=
  { representative with scope := fun s => s.serverLearnedWhere = false }

/-- Under that reading čl. 84 st. 2 is strictly narrower than čl. 73 st. 2 (a person whose residence
the server could not trace but who never moved during the procedure falls only under čl. 73),
both are in one act and rank, and neither has a priority clause: *lex specialis* settles the
collision in favour of the notice board. -/
theorem settled_if_server_finding : Settled posting representativeServerFinding :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2.1, ⟨false, false, false, false, true⟩, rfl, by simp [posting]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0041CrossCheck
