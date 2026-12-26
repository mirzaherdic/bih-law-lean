import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2673, cross-check (MH-2310)

Second formalization, written without reading `BihLaw.Findings.Bih2673` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2310 and the texts in `corpus/`.

**The texts**

* Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona čl. 32 st. 1 tač. a: "Skupština Kantona razrješava dužnosti člana Nezavisnog odbora u sljedećim slučajevima i to:
  a) ako prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan za člana Nezavisnog odbora;" čl. 26 tač. f: "Član
  Nezavisnog odbora mora ispunjavati sljedeće uslove: … f) da nije osuđivan za krivično djelo;"
* FBiH Krivični zakon čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
  novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne." Čl. 118 st. 1 tač. a counts among the
  legal consequences 'prestanak vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim
  pravnim osobama'. Čl. 14 st. 1: the General Part applies 'prema učiniteljima svih krivičnih djela propisanih zakonima u
  Federaciji'. Čl. 119 st. 1: the consequences begin when the judgment is final. Čl. 125 st. 7: after the deletion of the
  conviction the offender 'smatra se neosuđivanim'.

**Readings**

* The condition 'nije osuđivan' names no sanction, so a fine, too, ends it. The same law
  asks for a sentence of imprisonment where it means one (čl. 42 st. 1 tač. d, 'pravosnažna kazna zatvora', for the police
  commissioner).
* The dismissal for the conviction is the end of a function in a body of the canton's authority (the board is a body of the
  Assembly, čl. 24 st. 1, 'tijelo Skupštine Kantona'), so it is a legal consequence of the conviction in the sense of čl. 118 st. 1 tač. a. This is an
  inference: the canton's law does not use the name, and the Assembly has to take a decision, while under čl. 117 st. 3 the
  consequences begin by force of law. The name cannot decide, or čl. 117 st. 2 could be avoided by calling a consequence a
  condition. `bez_posljedice_nema_sukoba` shows what the other reading gives.
* The conduct is what the Assembly does **because of the conviction**. A dismissal on another ground (criminal proceedings
  pending, tač. g; absence; conflict of interest) is outside both norms here.
* The offender was an adult: čl. 14 st. 2 lets a special law provide otherwise for juveniles and younger adults.
* Čl. 28 st. 5 sends the procedure of dismissal to the federal law on appointments (12/03, 34/03, 11/13); its article
  on dismissal (čl. 14) is deleted, and čl. 7 st. 3 speaks of a pardoned conviction only, at appointment: it changes neither norm.
-/

namespace BihLaw.Findings.Bih2673CrossCheck

open BihLaw

/-- What the criminal court pronounced for the offence (KZ čl. 41, 59, 117 st. 2). -/
inductive Izreka where
  /-- imprisonment or long-term imprisonment, not suspended, with or without a fine beside it -/
  | zatvor
  /-- 'novčana kazna', alone -/
  | novcanaKazna
  | sudskaOpomena
  | uvjetnaOsuda
  | oslobodjenKazne
  deriving Repr, DecidableEq

/-- A person whom a court found guilty of a criminal offence, and the independent board. -/
structure Situation where
  /-- is a member of the Nezavisni odbor -/
  clanOdbora : Bool
  /-- had no conviction when appointed, so the condition was one 'na osnovu kojih je imenovan' and can cease -/
  neosudjivanKodImenovanja : Bool
  /-- the judgment became final during the term of office -/
  pravosnaznaTokomMandata : Bool
  /-- the offence is laid down by a law in the Federation (KZ čl. 14 st. 1), not only by the law of another legal order -/
  djeloPoZakonuUFederaciji : Bool
  izreka : Izreka
  /-- the conviction has been deleted (KZ čl. 125) -/
  osudaBrisana : Bool
  deriving Repr, DecidableEq

/-- What the Assembly does with the member because of the conviction. -/
inductive Postupak where
  | razrjesava
  | neRazrjesava
  deriving Repr, DecidableEq

def izvorKantona (clanak : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23"
    article := clanak }

def izvorKZ (clanak : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := clanak }

/-- čl. 32 st. 1 tač. a with čl. 26 tač. f: the Assembly dismisses a member who ceases to meet 'bilo koji od uslova na osnovu kojih je
imenovan'; one of them is that he was not convicted of a criminal offence, whatever the sanction and whichever law laid the
offence down. A deleted conviction no longer counts (KZ čl. 125 st. 7), written as an exception. -/
def razrjesenje : Norm Situation Postupak where
  source := izvorKantona "čl. 32 st. 1 tač. a u vezi sa čl. 26 tač. f"
  enacted := 20181005
  scope s := s.clanOdbora = true ∧ s.neosudjivanKodImenovanja = true ∧ s.pravosnaznaTokomMandata = true
  exceptions := [{ source := izvorKZ "čl. 125 st. 7", holds := fun s => s.osudaBrisana = true }]
  deontic := .duty fun _ c => c = .razrjesava

/-- The sanctions of KZ čl. 117 st. 2, after which no legal consequence can follow. -/
def bezPosljedica : Izreka → Prop
  | .zatvor => False
  | _ => True

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a and čl. 14 st. 1: after a fine, a judicial admonition, a suspended sentence or
a release from punishment for an offence of a law in the Federation, the conviction ends no function in a body of authority.
The rule holds for everybody, not only for members of the board. -/
def zabranaPosljedica : Norm Situation Postupak where
  source := izvorKZ "čl. 117 st. 2 u vezi sa čl. 118 st. 1 tač. a"
  enacted := 20030801
  scope s := s.djeloPoZakonuUFederaciji = true ∧ bezPosljedica s.izreka
  deontic := .duty fun _ c => c ≠ .razrjesava

/-- Every member convicted during the term for an offence of a law in the Federation, with one of the four sanctions and a
conviction not yet deleted, is a case of the conflict. Nothing settles it: the two laws belong to different legal orders and
neither has a clause that gives way. -/
theorem sukob (s : Situation) (h1 : s.clanOdbora = true) (h2 : s.neosudjivanKodImenovanja = true)
    (h3 : s.pravosnaznaTokomMandata = true) (h4 : s.djeloPoZakonuUFederaciji = true)
    (h5 : bezPosljedica s.izreka) (h6 : s.osudaBrisana = false) :
    GenuineConflictAt razrjesenje zabranaPosljedica s := by
  refine ⟨⟨⟨⟨h1, h2, h3⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨h4, h5⟩, fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne ?_ id id⟩
  · intro e he
    simp only [razrjesenje, List.mem_singleton] at he
    subst he
    simp [h6]
  · intro h
    cases h

/-- A member with no earlier conviction is fined by a final judgment during the term, for an offence of the FBiH Krivični zakon. -/
def novcanoKaznjen : Situation :=
  { clanOdbora := true, neosudjivanKodImenovanja := true, pravosnaznaTokomMandata := true
    djeloPoZakonuUFederaciji := true, izreka := .novcanaKazna, osudaBrisana := false }

/-- **The conflict.** Witness: a member of the independent board, unconvicted when appointed, is fined by a final judgment
for an offence of the FBiH Krivični zakon, and the conviction is not yet deleted. The canton's law orders the Assembly to
dismiss the member because the condition 'nije osuđivan' is no longer met; KZ čl. 117 st. 2 says that after a fine the
conviction cannot end a function in a body of authority. -/
theorem conflict : GenuineConflict razrjesenje zabranaPosljedica :=
  ⟨novcanoKaznjen, sukob _ rfl rfl rfl rfl trivial rfl⟩

/-- Control: after an unsuspended prison sentence čl. 117 st. 2 is silent and nothing collides. -/
theorem zatvor_nema_sukoba (s : Situation) (h : s.izreka = .zatvor) :
    ¬ GenuineConflictAt razrjesenje zabranaPosljedica s := by
  intro ⟨⟨_, hb, _⟩, _⟩
  have := hb.1.2
  rw [h] at this
  exact this

/-- Control: once the conviction is deleted, the person counts as not convicted and there is nothing to dismiss for. -/
theorem brisana_nema_sukoba (s : Situation) (h : s.osudaBrisana = true) :
    ¬ GenuineConflictAt razrjesenje zabranaPosljedica s :=
  not_genuine_of_defeated (.inl ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- The reading not taken: the dismissal is only the loss of a condition for the office and no legal consequence of the
conviction, so čl. 117 st. 2 leaves the Assembly free. -/
def zabranaUzUzeCitanje : Norm Situation Postupak :=
  { zabranaPosljedica with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides; the finding rests on čl. 118 st. 1 tač. a covering this dismissal. -/
theorem bez_posljedice_nema_sukoba : ¬ GenuineConflict razrjesenje zabranaUzUzeCitanje :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .razrjesava ⟨rfl, trivial⟩

end BihLaw.Findings.Bih2673CrossCheck
