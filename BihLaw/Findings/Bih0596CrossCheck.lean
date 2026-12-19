import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0596, cross-check (MH-686)

Second formalization, written without reading `BihLaw.Findings.Bih0596` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-686 and the text in
`corpus/fbih/zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine/` (33/02 with the eight amending acts applied,
`meta.json`; čl. 39 st. 2 and 4 and čl. 63 st. 2 and 3 as 7/13 čl. 1 and 2 wrote them).

**The texts** (Zakon o Poreznoj upravi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22):

* čl. 39 st. 2 ("IX - PLAĆANJE I IZMIRIVANJE POREZNIH OBAVEZA"): "Naznačene uplate određenog poreza izvršavaju se po
  sljedećem redoslijedu: - osnovni dug - glavnica, - troškovi prekršajnog postupka i prinudne naplate, - kazne i
  - kamate."
* čl. 39 st. 4: "Ako porezni obveznik ne naznači za koji porez ili kaznu vrši plaćanje, ili ako plaćanje vrši
  Porezna uprava prema čl. 50., 52. ili 54. ovog zakona, onda će se plaćanje vršiti u skladu sa stavom 2. ovog
  člana."
* čl. 52 st. 1 ("XI - PROCEDURE PRINUDNE NAPLATE"): "Naplata porezne obaveze iz novčanih sredstava poreznog obveznika
  se definira kao prijenos sredstava sa računa poreznog obveznika otvorenog u OOPP i prijenos tih sredstava na
  odgovarajuće račune prema rješenju o naplati porezne obaveze iz novčanih sredstava." (st. 2: the head of the tax
  office issues the decision; st. 3: the OOPP executes it.)
* čl. 63 st. 1: "Kada je postupak prinudne naplate okončan, sljedeći podatci se unose u spis za prisilnu naplatu: …"
* čl. 63 st. 2: "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne naplate, a potom za
  izmirenje osnovnog duga – glavnice, kazne i kamate na osnovni dug. Za dio porezne obaveze koji nije plaćen
  primjenjuje se postupak proglašenja porezne obaveze nenaplativom."
* čl. 63 st. 3: "Kada se po istom spisu vodi prinudna naplata više poreznih obaveza, naplaćeni iznos se koristi za
  izmirenje poreznih obaveza prema sljedećem redoslijedu: - troškovi postupka prinudne naplate, - …"

Read with them: čl. 3 tač. (7) (OOPP: "svako pravno lice koje posjeduje dozvolu za obavljanje platnog prometa");
čl. 43 st. 1 and 2 (enforced collection: measures to secure settlement, only for an obligation for which a payment
order was served and not paid on time); čl. 45 (starting enforced collection entails "5% od ukupne porezne obaveze kao
trošak prinudne naplate, ali ne manje od 100,00 KM"); čl. 53 (collection from securities, a means of chapter XI that
čl. 39 st. 4 does not list); čl. 54 st. 14 (proceeds of selling seized property go first to the costs of the
seizure, then "u skladu sa članom 39."); čl. 2 st. 1 (priority of the act over other laws only, nothing on its own
provisions).

**Situation type.** An amount credited against one taxpayer's tax obligation: how it came in (`means`: a payment of
the taxpayer, or the Tax Administration's collection under čl. 50, 52, 53 or 54), whether the taxpayer designated the
tax, whether it was collected in an enforced collection procedure and whether that procedure is concluded, whether
several obligations are enforced in the same file, whether it is the proceeds of selling seized property, and the
amounts in fening: the amount, the principal ("osnovni dug - glavnica") and the enforcement costs ("troškovi
postupka prinudne naplate").

**Conduct.** How much of the amount goes to the principal. Both orders fix it on their own: čl. 39 st. 2 puts the
principal first, so it takes `min amount principal`; čl. 63 st. 2 puts the enforcement costs first, so the principal
takes what remains of the amount after them, at most the principal. Costs of misdemeanour proceedings, fines and
interest come after the principal in čl. 39 st. 2 and after costs and principal in čl. 63 st. 2: they change neither
share, so they are left out.

**Conditions.**

* `principalFirst` (čl. 39 st. 4 with st. 2): the taxpayer pays without designating the tax ("ne naznači"), or the
  Tax Administration makes the payment under čl. 50, 52 or 54 ("plaćanje vrši Porezna uprava prema čl. 50., 52. ili
  54."). Exception: the proceeds of selling seized property under čl. 54 (st. 14 puts the costs of the seizure first
  and only then refers to čl. 39), kept apart as an `Exception`.
* `costsFirst` (čl. 63 st. 2): an amount collected ("iznos koji je naplaćen") in an enforced collection procedure,
  the procedure concluded (st. 1, "Kada je postupak prinudne naplate okončan", read as the condition of st. 2:
  st. 2's second sentence, on the unpaid part declared uncollectable, is about the end of the procedure; reading
  st. 2 without it only widens the norm and the witness meets it either way). Exception: several obligations
  enforced in the same file (st. 3 orders those; it also puts costs first, kept apart as an `Exception`).

**Witness.** A taxpayer with an unpaid principal of 1,000.00 KM under a served payment order; enforced collection
begins, so the enforcement costs are 100.00 KM (5% is 50 KM, below the 100 KM floor of čl. 45); the tax office's
decision under čl. 52 transfers 500.00 KM from the taxpayer's account, one obligation in the file, and the procedure
is concluded with the rest declared uncollectable. Under čl. 39 st. 4 (a payment the Tax Administration makes under
čl. 52) the 500 KM go to the principal; under čl. 63 st. 2 (an amount collected in a concluded enforced collection)
100 KM go to the costs and 400 KM to the principal. No allocation does both.

**Priority.** Both paragraphs are of one act and were written by one amending act (7/13 čl. 1 and 2), so neither is
later (posterior needs two acts). Neither yields to nor overrides the other: čl. 63 st. 2 says nothing of čl. 39, and
čl. 39 st. 4 names čl. 52 without "bez obzira na" or a reservation. Their conditions cross: an undesignated voluntary
payment outside enforcement falls under čl. 39 st. 4 only (`voluntary`), and an amount collected from securities
under čl. 53 in a concluded procedure falls under čl. 63 st. 2 only (`fromSecurities`). So specialis does not decide
(`unsettled_within_act_of_incomparable`). Read clause by clause, the čl. 52 alternative of čl. 39 st. 4 alone against
čl. 63 st. 2 still crosses: a čl. 52 transfer while the procedure is still running falls under it and not under
čl. 63 st. 2 (`genuine_account52_clause`).
-/

namespace BihLaw.Findings.Bih0596CrossCheck

open BihLaw

/-- How the amount came in. -/
inductive Means where
  /-- a payment the taxpayer makes -/
  | taxpayerPayment
  /-- the Tax Administration's collection under čl. 50 (statutory lien) -/
  | lien50
  /-- the Tax Administration's collection from the taxpayer's account in an OOPP under čl. 52 -/
  | account52
  /-- the Tax Administration's collection from the taxpayer's securities under čl. 53 -/
  | securities53
  /-- the Tax Administration's collection from the taxpayer's property under čl. 54 (pljenidba) -/
  | seizure54
  deriving DecidableEq

structure Situation where
  means : Means
  /-- the taxpayer designated the tax or fine the payment is for ("naznači za koji porez ili kaznu vrši plaćanje") -/
  designated : Bool
  /-- collected in a "postupak prinudne naplate" (chapter XI) -/
  enforcement : Bool
  /-- "postupak prinudne naplate okončan" (čl. 63 st. 1) -/
  concluded : Bool
  /-- "Kada se po istom spisu vodi prinudna naplata više poreznih obaveza" (čl. 63 st. 3) -/
  severalObligationsSameFile : Bool
  /-- "Prihod od prodaje imovine poreznog obveznika" seized under čl. 54 (čl. 54 st. 14) -/
  saleProceeds54 : Bool
  /-- the amount paid or collected, in fening -/
  amount : Nat
  /-- "osnovni dug - glavnica", in fening -/
  principal : Nat
  /-- "troškovi postupka prinudne naplate", in fening -/
  enforcementCosts : Nat

/-- The share of the amount applied to the principal, in fening. -/
structure Conduct where
  toPrincipal : Nat

def zpu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

/-- čl. 39 st. 4, its conditions: "Ako porezni obveznik ne naznači za koji porez ili kaznu vrši plaćanje, ili ako
plaćanje vrši Porezna uprava prema čl. 50., 52. ili 54. ovog zakona". -/
def PrincipalFirstScope (s : Situation) : Prop :=
  (s.means = .taxpayerPayment ∧ s.designated = false) ∨
    s.means = .lien50 ∨ s.means = .account52 ∨ s.means = .seizure54

/-- čl. 39 st. 4 with st. 2: "onda će se plaćanje vršiti u skladu sa stavom 2. ovog člana", and st. 2: "osnovni dug -
glavnica" first, then "troškovi prekršajnog postupka i prinudne naplate", "kazne", "kamate". The principal takes the
amount up to its size. Exception: čl. 54 st. 14, "Prihod od prodaje imovine poreznog obveznika se najprije koristi
za plaćanje troškova pljenidbe, a zatim za plaćanje porezne obaveze, kazne i kamate poreznog obveznika u skladu sa
članom 39. ovog zakona." No clause on priority over čl. 63. -/
def principalFirst : Norm Situation Conduct :=
  { source := zpu "čl. 39 st. 4"
    enacted := 20020727
    scope := PrincipalFirstScope
    exceptions := [{ source := zpu "čl. 54 st. 14",
                     holds := fun s => s.means = .seizure54 ∧ s.saleProceeds54 = true }]
    deontic := .duty fun s c => c.toPrincipal = min s.amount s.principal }

/-- čl. 63 st. 2, its conditions: "Iznos koji je naplaćen" in the enforced collection procedure, "Kada je postupak
prinudne naplate okončan" (st. 1). -/
def CostsFirstScope (s : Situation) : Prop :=
  s.enforcement = true ∧ s.concluded = true

/-- čl. 63 st. 2: "Iznos koji je naplaćen koristi se prvo za izmirenje troškova postupka prinudne naplate, a potom
za izmirenje osnovnog duga – glavnice, kazne i kamate na osnovni dug." The principal takes what remains after the
costs, up to its size. Exception: čl. 63 st. 3, several obligations enforced in the same file. No clause on priority
over čl. 39. -/
def costsFirst : Norm Situation Conduct :=
  { source := zpu "čl. 63 st. 2"
    enacted := 20020727
    scope := CostsFirstScope
    exceptions := [{ source := zpu "čl. 63 st. 3", holds := fun s => s.severalObligationsSameFile = true }]
    deontic := .duty fun s c => c.toPrincipal = min (s.amount - min s.amount s.enforcementCosts) s.principal }

/-- The witness: 500.00 KM transferred from the taxpayer's account under čl. 52 in a concluded enforced collection of
one obligation, principal 1,000.00 KM, enforcement costs 100.00 KM (čl. 45). -/
def witness : Situation :=
  { means := .account52, designated := false, enforcement := true, concluded := true,
    severalObligationsSameFile := false, saleProceeds54 := false,
    amount := 50000, principal := 100000, enforcementCosts := 10000 }

/-- An undesignated voluntary payment outside enforcement: čl. 39 st. 4 only. -/
def voluntary : Situation :=
  { witness with means := .taxpayerPayment, enforcement := false, concluded := false }

/-- An amount collected from securities under čl. 53 in a concluded enforced collection: čl. 63 st. 2 only. -/
def fromSecurities : Situation :=
  { witness with means := .securities53 }

/-- A transfer under čl. 52 while the enforced collection is still running: the čl. 52 clause of čl. 39 st. 4 only. -/
def running52 : Situation :=
  { witness with concluded := false }

theorem collide : Collide principalFirst costsFirst witness := by
  refine ⟨⟨Or.inr (Or.inr (Or.inl rfl)), ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he; simp [principalFirst] at he; subst he; simp [witness]
  · intro e he; simp [costsFirst] at he; subst he; simp [witness]
  · intro c ⟨h1, h2⟩
    simp only [witness] at h1 h2
    rw [h1] at h2
    exact absurd h2 (by decide)

/-- In the witness, čl. 39 st. 4 sends all 500 KM to the principal and čl. 63 st. 2 only 400 KM; the two are
provisions of one act and amending act, neither yields nor overrides, and their conditions cross, so no priority rule
decides: a genuine conflict. -/
theorem conflict : GenuineConflict principalFirst costsFirst := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := voluntary) (Or.inl ⟨rfl, rfl⟩) (fun h => by cases h.1)
  · exact not_moreSpecific_of (t := fromSecurities) ⟨rfl, rfl⟩
      (fun h => by rcases h with ⟨h, _⟩ | h | h | h <;> cases h)

/-- The čl. 52 clause of čl. 39 st. 4 alone, as a norm. -/
def principalFirst52 : Norm Situation Conduct :=
  { principalFirst with
    source := zpu "čl. 39 st. 4 (čl. 52)"
    scope := fun s => s.means = .account52 }

/-- Read clause by clause, the čl. 52 alternative still collides with čl. 63 st. 2 in the witness and their
conditions still cross. -/
theorem genuine_account52_clause : GenuineConflict principalFirst52 costsFirst := by
  refine ⟨witness, ⟨⟨rfl, collide.1.2⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := running52) rfl (fun h => by cases h.2)
  · exact not_moreSpecific_of (t := fromSecurities) ⟨rfl, rfl⟩ (fun h => by cases h)

end BihLaw.Findings.Bih0596CrossCheck
