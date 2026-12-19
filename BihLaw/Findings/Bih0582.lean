import BihLaw.Defects

/-!
# BIH-0582: Rule 4 of the state Pravilnik o medicinskim sredstvima (čl. 12), "Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom", read against čl. 4 st. 2 tač. a

Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; 21/22 applied in `corpus/`, it does not touch
čl. 2, 4, 9–12). Rejected candidate, proved here (MH-648).

čl. 12 (Rule 4, heading "Medicinska sredstva koja su u kontaktu s oštećenom kožom"): "Sva neinvazivna medicinska
sredstva koja dolaze u kontakt s oštećenom kožom razvrstavaju se u: a) Klasu I; … povezi za rane, zavoji za rane …".
čl. 4 st. 2: "Medicinska se sredstva, prema svojoj prirodi, vezanosti uz izvor energije, i drugim svojstvima
razvrstavaju na: a) neinvazivna medicinska sredstva (koja nisu u kontaktu s korisnikom ili su u kontaktu samo s
neoštećenom kožom); b) invazivna medicinska sredstva (koja prodiru u tijelo kroz kožu, prirodne ili vještačke
otvore); c) aktivna medicinska sredstva (koja se koriste odvojeno, ili u kombinaciji s drugim medicinskim sredstvima i
daju podatke za otkrivanje nepravilnosti, dijagnozu, praćenje ili liječenje fizioloških smetnji, bolesti ili
kongenitalnih anomalija)." The candidate claimed that, with the bracket of tač. a as a definition, no device is both
non-invasive and in contact with damaged skin.

**Why the claim fails.** The rulebook's definitions article is čl. 2 st. 1 ("Izrazi upotrijebljeni u ovom
Pravilniku, ako nije drukčije određeno, imaju sljedeće značenje"). It defines "invazivna medicinska sredstva su ona
sredstva koja prodiru u tijelo kroz kožu, prirodne ili vještačke otvore" (tač. a) and "aktivna medicinska sredstva su
ona sredstva čije djelovanje ovisi od električne energije ili bilo kojeg izvora energije …" (tač. f), and does not
define non-invasive devices: they are the devices that are not invasive. The brackets of čl. 4 st. 2 are descriptions,
not definitions:
* the bracket of tač. c does not repeat the definition of active devices (čl. 2 tač. f) but copies the words of
  čl. 2 tač. h on "neaktivna medicinska sredstva za dijagnostiku" ("se koriste odvojeno ili u kombinaciji s drugim
  medicinskim sredstvima i daju podatke za otkrivanje nepravilnosti, dijagnozu, praćenje ili liječenje fizioloških
  smetnji, bolesti ili kongenitalnih anomalija"); read as a definition it would contradict čl. 2 tač. f;
* the bracket of tač. a is the heading of Rule 1 (čl. 9: "Medicinska sredstva koja nisu u kontaktu s korisnikom ili su
  u kontaktu samo s neoštećenom kožom"), one of the four rules of Glava II, "RAZVRSTAVANJE NEINVAZIVNIH MEDICINSKIH
  SREDSTAVA", which also holds Rule 2 (devices channelling blood for transfusion), Rule 3 ("Sva neinvazivna medicinska
  sredstva namijenjena za promjenu biološkog ili kemijskog sastava krvi …") and Rule 4 itself: the rulebook classes
  among non-invasive devices exactly those the bracket would leave out;
* čl. 4 st. 2 sorts every device ("Medicinska se sredstva … razvrstavaju na"); a wound dressing penetrates no body
  opening, is not active, and on the bracket reading would be of no kind at all.
So "neinvazivna" in čl. 12 means "not invasive" in the sense of čl. 2 st. 1 tač. a, and a wound dressing on a wound
is a case of Rule 4 (`live`). Only on the bracket reading is the rule dead (`dead_on_bracket`).

Modelling choices. A situation is a medical device and how it is used. Contact with damaged skin is contact with the
user and not only with intact skin (`damagedImpliesContact`, `damagedNotOnlyIntact`): that is what makes the bracket
reading kill the rule. Conduct: the device is classified under Rule 4.
-/

namespace BihLaw.Findings.Bih0582

open BihLaw

/-- A medical device and how it is used. -/
structure Device where
  /-- it penetrates the body through the skin or a natural or artificial opening (čl. 2 st. 1 tač. a) -/
  penetratesBody : Bool
  /-- it is in contact with the user -/
  contactWithUser : Bool
  /-- it is in contact only with intact skin -/
  contactOnlyIntactSkin : Bool
  /-- it comes into contact with damaged skin (čl. 12) -/
  contactDamagedSkin : Bool
  damagedImpliesContact : contactDamagedSkin = true → contactWithUser = true
  damagedNotOnlyIntact : contactDamagedSkin = true → contactOnlyIntactSkin = false

/-- What "neinvazivna" means. -/
inductive Reading where
  /-- not invasive in the sense of čl. 2 st. 1 tač. a, the definitions article -/
  | notInvasive
  /-- the bracket of čl. 4 st. 2 tač. a read as a definition -/
  | bracket
  deriving DecidableEq

def NonInvasive : Reading → Device → Prop
  | .notInvasive, d => d.penetratesBody = false
  | .bracket, d => d.contactWithUser = false ∨ d.contactOnlyIntactSkin = true

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 4/10, 21/22", article }

/-- čl. 12 (Rule 4, quoted in the module header), on reading `r`.

Conditions encoded, joined: the device is non-invasive (read by `r`) and comes into contact with damaged skin.
Compliant: it is classified under Rule 4 (class I, IIa, IIb or III by its use). -/
def rule4At (r : Reading) : Norm Device Bool :=
  { source := src "čl. 12",
    enacted := 20100127,
    scope := fun d => NonInvasive r d ∧ d.contactDamagedSkin = true,
    deontic := .duty fun _ classified => classified = true }

/-- A wound dressing applied to a wound: it penetrates no body opening and touches the damaged skin. -/
def woundDressing : Device :=
  { penetratesBody := false, contactWithUser := true, contactOnlyIntactSkin := false, contactDamagedSkin := true,
    damagedImpliesContact := fun _ => rfl, damagedNotOnlyIntact := fun _ => rfl }

/-- The rejection of BIH-0582, proved: with "neinvazivna" read as "not invasive" (čl. 2 st. 1 tač. a), Rule 4 has a
case. -/
theorem live : ¬ DeadRule (rule4At .notInvasive) :=
  not_deadRule_of_scope (s := woundDressing) ⟨rfl, rfl⟩

/-- Control: with the bracket of čl. 4 st. 2 tač. a read as a definition, Rule 4 would have no case. -/
theorem dead_on_bracket : DeadRule (rule4At .bracket) := by
  intro d ⟨hn, hd⟩
  have hc := d.damagedImpliesContact hd
  have ho := d.damagedNotOnlyIntact hd
  rcases hn with h | h
  · rw [hc] at h
    exact Bool.noConfusion h
  · rw [ho] at h
    exact Bool.noConfusion h

end BihLaw.Findings.Bih0582
