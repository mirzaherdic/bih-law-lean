import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1702, cross-check (MH-1507)

Second formalization, written without reading `BihLaw.Findings.Bih1702` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1507 and the texts in `corpus/fbih/zakon-o-licnom-imenu/` (whole act),
`corpus/fbih/zakon-o-maticnim-knjigama/` (čl. 9, 48, 50, 74) and `corpus/fbih/zakon-o-prekrsajima/` (čl. 2, 4, 13).

**The texts** (Zakon o ličnom imenu, 7/12):

* čl. 20: "Novčanom kaznom u iznosu od 500,00 KM do 1.500,00 KM bit će kažnjen za prekršaj matičar ili odgovorno lice organa
  starateljstva ako: … 5) odmah po pravomoćnosti rješenje o promjeni ličnog imena ne dostavi matičaru ili drugim organima iz
  člana 17. stav 1. ovog zakona."
* čl. 17 st. 1: "Rješenje o promjeni ličnog imena dostavlja se odmah po pravomoćnosti matičaru koji vodi matične knjige …, organu
  koji vodi evidencije o građanima … i drugim organima …".
* čl. 15 st. 1: "O zahtjevu za promjenu ličnog imena rješava kantonalno ministarstvo unutrašnjih poslova …".
* Zakon o prekršajima (63/14, 19/25) čl. 2 st. 2: "Odgovornost za prekršaj pretpostavlja izvršenu ili propuštenu protivpravnu
  skrivljenu radnju …"; čl. 13: the offence is committed when the offender "radio ili bio dužan raditi".

**Readings.**

* The item is read with the paragraph it cites: it fines the omission of the delivery čl. 17 st. 1 orders. An omission is unlawful
  only if the person had to act, so the duty is a condition of the offence.
* Čl. 17 st. 1 is in the passive and names no sender. The sender is the body whose decision it is: the ministry of čl. 15 st. 1, which
  čl. 17 st. 4 calls the one 'koje je donijelo rješenje' and which alone knows when it becomes final. The Zakon o matičnim
  knjigama says the same: čl. 48 (the competent body delivers its act to the registrar) and čl. 50 st. 2.
* Read for the rule's life, the duties the act does lay on the two persons were looked for. The registrar forwards **statements**
  within three days (čl. 8 st. 6, 10 st. 4, 12 st. 3), not decisions on a change of name. The guardianship body determines a
  child's name (čl. 6 st. 4 and 8) and decides the parents' dispute (čl. 13 st. 3), which decision is enclosed with the request;
  neither is a 'rješenje o promjeni ličnog imena'.
* Without the duty, the item would fine any registrar for not sending a decision another body made; that reading has cases
  (`literal_reading_live`) and is not taken.
-/

namespace BihLaw.Findings.Bih1702CrossCheck

open BihLaw

inductive Lice where
  | maticar
  | odgovornoLiceOrganaStarateljstva
  /-- the official answering for the cantonal ministry of the interior (čl. 15 st. 1) -/
  | odgovornoLiceMinistarstva
  deriving Repr, DecidableEq

inductive Akt where
  /-- čl. 15 st. 1, 17 st. 1 -/
  | rjesenjeOPromjeni
  /-- a statement on a name taken by the registrar (čl. 8, 10, 12) -/
  | izjavaKodMaticara
  /-- the guardianship body's decision (čl. 6 st. 4 and 8, 13 st. 3) -/
  | odlukaOrganaStarateljstva
  deriving Repr, DecidableEq

/-- The recipients čl. 20 tač. 5 names. -/
inductive Primalac where
  | maticar
  /-- the other bodies of čl. 17 st. 1 -/
  | drugiOrgan
  deriving Repr, DecidableEq

structure Situation where
  lice : Lice
  akt : Akt
  primalac : Primalac
  pravomocno : Bool
  dostavljenoOdmah : Bool
  deriving Repr, DecidableEq

/-- Who owes the delivery of which act to whom: the ministry its decision, to every recipient (čl. 17 st. 1 with čl. 15 st. 1); the
registrar a statement, to the registrar who keeps the birth register (čl. 8 st. 6, 10 st. 4, 12 st. 3). -/
def duguje : Lice → Akt → Primalac → Prop
  | .odgovornoLiceMinistarstva, .rjesenjeOPromjeni, _ => True
  | .maticar, .izjavaKodMaticara, .maticar => True
  | _, _, _ => False

/-- An offence of not delivering a final decision on a change of name at once, for the persons `krug`, where `duznost` made
them deliver it. The conduct is the fine in KM. -/
def prekrsaj (krug : Lice → Prop) (duznost : Lice → Akt → Primalac → Prop) : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu"
      gazette := "Službene novine Federacije BiH 7/12", article := "čl. 20 tač. 5" }
  enacted := 20120202
  scope s := krug s.lice ∧ s.akt = .rjesenjeOPromjeni ∧ s.pravomocno = true ∧ s.dostavljenoOdmah = false ∧
    duznost s.lice s.akt s.primalac
  deontic := .duty fun _ kazna => 500 ≤ kazna ∧ kazna ≤ 1500

/-- "matičar ili odgovorno lice organa starateljstva" -/
def krug20 (l : Lice) : Prop := l = .maticar ∨ l = .odgovornoLiceOrganaStarateljstva

/-- Čl. 20 tač. 5 as in force. -/
def rule : Norm Situation Nat := prekrsaj krug20 duguje

/-- Neither person čl. 20 names owes the delivery of a decision on a change of name, to any recipient; so none can omit it. -/
theorem defect : DeadRule rule := by
  intro s ⟨hk, ha, _, _, hd⟩
  rw [ha] at hd
  rcases hk with h | h <;> rw [h] at hd <;> exact hd

/-! ## Controls -/

/-- Addressed to the ministry's official, the item would have cases. -/
theorem repaired_live : ¬ DeadRule (prekrsaj (· = .odgovornoLiceMinistarstva) duguje) :=
  not_deadRule_of_scope
    (s := (⟨.odgovornoLiceMinistarstva, .rjesenjeOPromjeni, .maticar, true, false⟩ : Situation))
    ⟨rfl, rfl, rfl, rfl, trivial⟩

/-- The reading not taken: no duty behind the omission. -/
theorem literal_reading_live : ¬ DeadRule (prekrsaj krug20 fun _ _ _ => True) :=
  not_deadRule_of_scope (s := (⟨.maticar, .rjesenjeOPromjeni, .drugiOrgan, true, false⟩ : Situation))
    ⟨Or.inl rfl, rfl, rfl, rfl, trivial⟩

end BihLaw.Findings.Bih1702CrossCheck
