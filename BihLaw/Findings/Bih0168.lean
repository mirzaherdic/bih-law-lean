import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0168 (rejected): fine for operating an institution 'not foreseen by the network plans' (ZZZ čl. 216 st. 1 tač. 25) vs a new private institution admitted after the network decision on a local elaborat rješenje (ZZZ čl. 222 st. 1, čl. 108 st. 2 as amended by 62/25)

Zakon o zdravstvenoj zaštiti (RS; Službeni glasnik Republike Srpske 57/22, 62/25, 59/26; not an official
consolidated text, 57/22 with 62/25 and 59/26 applied by hand). Formalized in MH-451.

Before 62/25, čl. 108 st. 2 let the institutions it lists be founded and start work 'u skladu sa ovim zakonom i ako
je predviđena planovima mreže zdravstvenih ustanova iz čl. 106. i 107. ovog zakona'. 62/25 čl. 38 deleted the
network words: čl. 108 st. 2 now reads 'Zdravstvena ustanova iz čl. 64, 65, 66, 67, … ovog zakona osniva se i
počinje sa radom u skladu sa ovim zakonom.' 62/25 čl. 16 deleted 'a osniva se u skladu sa planom mreže …' from
čl. 67 (pharmacies), and 62/25 čl. 68 replaced čl. 222: '(1) Po donošenju mreže zdravstvenih ustanova iz člana 106.
ovog zakona, nova privatna zdravstvena ustanova iz člana 63. t. 1), 2), 3), 4), 5), 6), 8), 9), 10) i 11) ovog
zakona može podnijeti zahtjev iz člana 108. stav 8. ovog zakona ako lokalna samouprava na osnovu elaborata o
opravdanosti osnivanja zdravstvene ustanove, … rješenjem utvrdi da postoje društveno opravdani razlozi za osnivanjem
zdravstvene ustanove.' The minister's rješenje (čl. 108 st. 8) and the court registration (čl. 108 st. 10) then let
it start work (čl. 109a st. 1 forbids starting only without them).

čl. 216 st. 1, which 62/25 left as it was at this point (its new points 27 and 28 come after it): 'Novčanom kaznom
od 5.000 KM do 50.000 KM kazniće se za prekršaj pravno lice ako: … 25) obavlja djelatnost zdravstvene ustanove iz
čl. 67, 69, 72, 75, 76, 77, 78, 85. i 89. ovog zakona, a nije predviđena planovima mreže zdravstvenih ustanova
(član 108. stav 2),'. The act still calls the network decision 'plan mreže' in čl. 29 t. 5 and čl. 30 st. 4 t. 2
(proposed by the Odbor za zdravstvo, as čl. 106 st. 1 has the decision proposed), so 'planovi mreže' has a meaning
in the act: the network decisions of čl. 106 and 107.

Two readings of tač. 25.
* Literally (`Reading.literal`), operating a pharmacy, specialist clinic or specialist centre the network decision
  does not foresee is an offence, whatever the act otherwise allows. A pharmacy admitted under čl. 222 st. 1 after
  the network decision, before the next one (the decision may be changed only six months after its adoption,
  čl. 221 st. 5; nothing makes the local rješenje an entry in the network), is then fined for operating as the
  act lets it (`literal_collides`), and so is every such institution outside the network
  (`literal_every_outside_network`): the literal reading empties čl. 222 st. 1 for these kinds wherever it
  matters.
* With its bracket (`Reading.contraryTo108`), tač. 25 sanctions operating such an institution outside the network
  in breach of čl. 108 st. 2, the provision the bracket cites as breached, as the points of čl. 216 st. 1 cite the
  provision each sanctions. Since 62/25 that paragraph requires only founding and starting work 'u skladu sa ovim
  zakonom', which a čl. 222 institution with the minister's rješenje and registration has done. Read so, the
  provisions never collide (`compatible`). The network condition the penal point repeats is the one 62/25 deleted
  from čl. 108 st. 2 and čl. 67; the point was not updated, as the next one was not either (tač. 26 still cites
  'član 108. stav 13', the costs, where the duty to notify changes is now st. 14).

The literal reading would fine what the same amending law admitted; the bracket reading is the act's. The finding
is rejected (as BIH-0166 for the same reading of a penal point's bracket). The stale references of tač. 25 and 26
are not mechanical errors the linter records: both cited paragraphs exist.

Modelling choices.
* Situation: an institution of a kind both provisions name (pharmacy čl. 67 / čl. 63 t. 5, specialist clinic čl. 72
  / t. 8, specialist centre čl. 75 / t. 9) founded by a legal person: whether it is a new private institution
  founded after the local network decision (čl. 106), whether that decision foresees it, and whether it holds the
  local rješenje of čl. 222 st. 1, the minister's rješenje of čl. 108 st. 8 and the court registration.
* Conduct: the institution operates or does not.
* čl. 222 st. 1 with čl. 108 st. 1, 2, 8 and čl. 109a st. 1 (a contrario) is a permission to operate; tač. 25 a
  prohibition (a duty not to operate), on each reading.
-/

namespace BihLaw.Findings.Bih0168

/-- The kinds of institution named by both čl. 216 st. 1 tač. 25 and čl. 222 st. 1. -/
inductive Kind where
  | pharmacy
  | specialistClinic
  | specialistCentre
  deriving Repr, DecidableEq

/-- A health institution founded by a legal person. -/
structure Institution where
  kind : Kind
  /-- A new private institution founded after the local network decision (čl. 222 st. 1). -/
  newPrivateAfterNetwork : Bool
  /-- The network decision of čl. 106 foresees it. -/
  inNetwork : Bool
  /-- The local self-government's rješenje on socially justified reasons (čl. 222 st. 1). -/
  localRjesenje : Bool
  /-- The minister's rješenje that the conditions for starting work are met (čl. 108 st. 8). -/
  ministerRjesenje : Bool
  /-- Entered in the court register (čl. 108 st. 10, čl. 109a st. 1). -/
  registered : Bool
  deriving Repr

inductive Conduct where
  | operates
  | doesNotOperate
  deriving Repr, DecidableEq

/-- The readings of čl. 216 st. 1 tač. 25. -/
inductive Reading where
  | literal
  /-- Operating outside the network in breach of čl. 108 st. 2. -/
  | contraryTo108
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 57/22, 62/25, 59/26", article }

/-- Founded and started work 'u skladu sa ovim zakonom' (čl. 108 st. 2): the minister's rješenje and the
registration, and for a new private institution after the network decision the local rješenje of čl. 222 st. 1. -/
def foundedPerLaw (i : Institution) : Prop :=
  i.ministerRjesenje = true ∧ i.registered = true ∧
    (i.newPrivateAfterNetwork = true → i.localRjesenje = true)

/-- čl. 222 st. 1: "Po donošenju mreže zdravstvenih ustanova iz člana 106. ovog zakona, nova privatna zdravstvena
ustanova iz člana 63. t. 1), 2), 3), 4), 5), 6), 8), 9), 10) i 11) ovog zakona može podnijeti zahtjev iz člana 108.
stav 8. ovog zakona ako lokalna samouprava … rješenjem utvrdi da postoje društveno opravdani razlozi za osnivanjem
zdravstvene ustanove.", with čl. 108 st. 2 ("… osniva se i počinje sa radom u skladu sa ovim zakonom."), st. 8 (the
minister's rješenje) and čl. 109a st. 1 a contrario ("Zabranjeno je zdravstvenoj ustanovi da počne sa radom bez
rješenja kojim se utvrđuje ispunjenost uslova … i rješenja o upisu u sudski registar poslovnih subjekata.").

Conditions encoded: a new private institution after the network decision, with the local rješenje, the minister's
rješenje and the registration. Allows: it operates. -/
def admitted : Norm Institution Conduct :=
  { source := src "čl. 222 st. 1, čl. 108 st. 2, 8, čl. 109a st. 1 (a contrario)"
    scope := fun i => i.newPrivateAfterNetwork = true ∧ i.localRjesenje = true ∧
      i.ministerRjesenje = true ∧ i.registered = true
    deontic := .permission fun _ c => c = .operates }

/-- When tač. 25 governs, on each reading. -/
def tac25Scope : Reading → Institution → Prop
  | .literal, i => i.inNetwork = false
  | .contraryTo108, i => i.inNetwork = false ∧ ¬ foundedPerLaw i

/-- čl. 216 st. 1 tač. 25: "Novčanom kaznom od 5.000 KM do 50.000 KM kazniće se za prekršaj pravno lice ako: …
25) obavlja djelatnost zdravstvene ustanove iz čl. 67, 69, 72, 75, 76, 77, 78, 85. i 89. ovog zakona, a nije
predviđena planovima mreže zdravstvenih ustanova (član 108. stav 2),".

Conditions encoded: the institution is not foreseen by the network decision; on the bracket reading, also not
founded and started in accordance with the act (čl. 108 st. 2). Compliant: it does not operate. -/
def tac25 (r : Reading) : Norm Institution Conduct :=
  { source := src "čl. 216 st. 1 tač. 25"
    scope := tac25Scope r
    deontic := .duty fun _ c => c = .doesNotOperate }

/-- A private pharmacy founded in 2026 after the network decision, on the local rješenje of čl. 222 st. 1, holding
the minister's rješenje and registered, not in the network decision. -/
def newPharmacy : Institution :=
  { kind := .pharmacy, newPrivateAfterNetwork := true, inNetwork := false, localRjesenje := true,
    ministerRjesenje := true, registered := true }

/-- On the literal reading the permission and tač. 25 collide on the new pharmacy. -/
theorem literal_collides : Collide admitted (tac25 .literal) newPharmacy :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .operates, rfl, fun h => Conduct.noConfusion h⟩

/-- On the literal reading every institution čl. 222 st. 1 admits outside the network collides with tač. 25. -/
theorem literal_every_outside_network (i : Institution) (ha : admitted.applies i)
    (hn : i.inNetwork = false) : Collide (tac25 .literal) admitted i :=
  ⟨Norm.applies_of_no_exceptions rfl hn, ha, .operates, rfl, fun h => Conduct.noConfusion h⟩

/-- On the bracket reading they never collide. -/
theorem compatible (i : Institution) : ¬ Collide admitted (tac25 .contraryTo108) i := by
  intro ⟨⟨⟨_, hl, hm, hr⟩, _⟩, ⟨⟨_, hnot⟩, _⟩, _⟩
  exact hnot ⟨hm, hr, fun _ => hl⟩

/-- So, on the act's reading, the two are in no genuine conflict in any situation. -/
theorem no_genuine (i : Institution) : ¬ GenuineConflictAt admitted (tac25 .contraryTo108) i :=
  fun h => compatible i h.1

end BihLaw.Findings.Bih0168
