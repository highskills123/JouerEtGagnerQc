/* Shadow Siege: Ascension. Original deterministic strategy simulation. */
(function(root){'use strict';
const COLS=10,ROWS=8,CELL=60,WAVES=10;
const TOWERS={
 blade:{name:'Blade Guardian',symbol:'⚔',cost:70,damage:21,range:1.65,interval:.58,color:'#ffbd72',desc:'Rapid sword strikes. Excellent against scouts.'},
 frost:{name:'Frost Mage',symbol:'❄',cost:105,damage:16,range:2.1,interval:.88,color:'#78e5ff',desc:'Slows targets for two seconds. Controls fast enemies.'},
 spirit:{name:'Spirit Archer',symbol:'✦',cost:125,damage:43,range:2.65,interval:1.1,color:'#fc83cb',desc:'Long-range piercing arrows. Effective against armor.'},
 nova:{name:'Nova Shrine',symbol:'✹',cost:155,damage:31,range:1.85,interval:1.15,color:'#bda4ff',desc:'Explosive area damage against groups.'},
 thunder:{name:'Thunder Monk',symbol:'ϟ',cost:145,damage:34,range:2.35,interval:1.05,color:'#ffe567',desc:'Chain lightning hits up to three enemies.'},
 flame:{name:'Ember Witch',symbol:'♨',cost:135,damage:26,range:2.05,interval:.9,color:'#ff8265',desc:'Ignites enemies for sustained damage; ideal against shields.'},
 prism:{name:'Prism Scribe',symbol:'◬',cost:100,damage:17,range:2.2,interval:1.2,color:'#94ffdf',shieldMultiplier:1.6,wardBreakTime:2.4,desc:'Deals 60% more damage to shields. Hits silence a Lantern Warden’s protective links for 2.4 seconds.'},
 bell:{name:'Lotus Bell',symbol:'♧',cost:135,damage:23,range:2.35,interval:1.6,color:'#dcbaff',echoDelay:.55,echoRadius:1.2,echoSlow:1.8,desc:'Rings a fixed area after a short delay, damaging and slowing enemies still inside. Best near bends and Frost Mages.'},
 gale:{name:'Gale Fan',symbol:'≋',cost:120,damage:18,range:2.15,interval:1.7,color:'#aef0ce',push:.75,pushGuard:3,desc:'Pushes a normal foe back 0.75 tiles. Each foe resists further pushes for 3 seconds. Bosses and Titans cannot be pushed.'},
 sun:{name:'Sun Herald',symbol:'☀',cost:130,damage:12,range:1.65,interval:1.4,color:'#ffe196',auraRadius:1.6,auraInterval:.85,desc:'Attacks nearby foes and shortens other guardians’ attack intervals by 15% within 1.6 tiles. Auras do not stack or affect Sun Heralds or heroes.'},
 moon:{name:'Moon Lance',symbol:'☾',cost:155,damage:28,range:2.65,interval:.75,color:'#c6b5ff',desc:'Each third consecutive attack on the same enemy deals double damage. Switching targets or starting a new wave resets the sequence.'},
 tide:{name:'Tide Keeper',symbol:'≈',cost:125,damage:14,range:2.05,interval:1.45,color:'#70dce6',tideRadius:1.05,tideSlow:1.15,desc:'A water pulse damages and briefly slows nearby enemies, washing away Mist Courier haste and Solar Colossus haste. Effective against clustered foes.'},
 phoenix:{name:'Phoenix Brazier',symbol:'♨',cost:165,damage:18,range:1.95,interval:1.5,color:'#ffc185',fireRadius:1.0,fireDuration:3,desc:'Ignites all enemies in a fiery burst around its target. Burns do not stack; pair with shield-breaking guardians against Cinder Carapace.'},
 glacier:{name:'Glacier Ronin',symbol:'❖',cost:145,damage:28,range:2.05,interval:1.0,color:'#9de9ff',chilledBonus:1.5,desc:'Deals 50% extra damage to a target already slowed or frozen. Does not apply slow itself; pair with Frost Mage, Lotus Bell, Tide Keeper or Yuki.'},
 exorcist:{name:'Seal Monk',symbol:'⊘',cost:155,damage:24,range:2.25,interval:1.4,color:'#b4e4da',silenceTime:2.5,desc:'Hits silence Dusk Binder, Rune Leech, Null Scribe and Glass Mender for 2.5 seconds, suppressing their support abilities. Also silences Dawn Purifier, Briar Herald, Undertow Eel, Coral Siren and Lantern Devourer. Silence does not stack and does not affect boss abilities.'},
 quill:{name:'Runic Quill',symbol:'✎',cost:145,damage:18,range:2.45,interval:1.3,color:'#d6caff',scribeTime:2.8,heroBonus:1.4,desc:'Marks a surviving foe for 2.8 seconds. The next normal hero attack on it deals 40% more damage and consumes the mark. Active skills do not consume it, and marks never stack.'},
 dial:{name:'Tempo Dial',symbol:'◴',cost:140,damage:19,range:2.25,interval:1.0,color:'#b6d8ff',pushRecovery:1.2,desc:'Each hit removes 1.2 seconds from temporary knockback resistance. Pair with Gale Fan, Rift Hammer or Sora. Does not push by itself or bypass a boss, Titan or Anchor shield immunity.'},
 harp:{name:'Harmony Harp',symbol:'♫',cost:150,damage:20,range:2.4,interval:1.5,color:'#edadd9',harmonicTime:3,harmonicBonus:1.3,desc:'Marks a surviving enemy for three seconds. The next direct hit by a different guardian deals 30% extra damage and consumes the mark. Marks never stack; hero hits do not consume them.'},
 rift:{name:'Rift Hammer',symbol:'◆',cost:165,damage:36,range:1.65,interval:1.8,color:'#efbc8e',shieldMultiplier:2.25,breakPush:1.15,pushGuard:3,desc:'Deals 125% extra shield damage. A hit that actually breaks a shield knocks a surviving ordinary foe back 1.15 tiles. Does not push unshielded enemies.'},
 cinderblade:{name:'Cinder Duelist',symbol:'⟐',cost:150,damage:30,range:1.9,interval:.95,color:'#ffb674',burnBonus:1.45,desc:'Deals 45% extra direct damage to enemies already burning. Does not ignite or consume the burn; pair with Ember Witch, Phoenix Brazier or Akira.'},
 beacon:{name:'Moon Beacon',symbol:'☽',cost:150,damage:17,range:2.05,interval:1.2,color:'#cbd7ff',revealRadius:1.8,desc:'Passively reveals Phase Stalkers within 1.8 tiles, ending their one-time veil immediately even while the Beacon is cooling down. Also fires modest direct attacks.'},
 twilight:{name:'Twilight Archer',symbol:'✧',cost:160,damage:30,range:2.45,interval:1.15,color:'#eab0ec',twilightBonus:1.8,desc:'Deals 80% extra damage against enemies simultaneously burning and slowed or frozen. Does not apply either status itself; pair Ember Witch and Frost Mage.'},
 gate:{name:'Gate Sentinel',symbol:'♜',cost:150,damage:24,range:2.35,interval:1.05,color:'#f6d39b',gateBonus:1.75,desc:'Deals 75% extra damage in the final three path segments before the shrine. A last line of defense; use placement preview to cover the final stretch.'},
 obsidian:{name:'Obsidian Needle',symbol:'⟡',cost:145,damage:19,range:2.35,interval:1.15,color:'#e7a3d9',repairBlockTime:3,desc:'Marks ordinary shield-bearing foes for 3 seconds: Glass Mender repairs and Jade Scarab shield regeneration are blocked. Does not affect boss wards or normal health healing.'},
 opalspear:{name:'Opal Spear',symbol:'✦',cost:165,damage:31,range:2.45,interval:1.05,color:'#dccbff',etcherBonus:1.5,desc:'Deals 50% more direct damage to foes with an active Moon Etcher mark. The attack does not spend or refresh the mark; the hero can still consume it with a skill. Unmarked targets take normal damage.'},
 etcher:{name:'Moon Etcher',symbol:'☙',cost:155,damage:19,range:2.4,interval:1.3,color:'#e6c3ff',skillMarkTime:3.5,skillBonus:1.25,desc:'Marks surviving foes for 3.5 seconds. The next active hero skill hit deals 25% extra damage and consumes the mark. Removes Opal Ward immediately. Normal hero attacks do not consume marks; no stacking.'},
 oath:{name:'Oathbreaker Knight',symbol:'⚜',cost:170,damage:31,range:2.4,interval:1.15,color:'#ffd9a6',bossChargeBonus:1.6,desc:'Deals 60% extra direct damage to actively charging bosses. Starts with Boss target priority. Does not automatically interrupt rituals; use each boss’s proper counter.'},
 pearl:{name:'Pearl Sentinel',symbol:'◉',cost:150,damage:20,range:2.2,interval:1.3,color:'#ffe0eb',pearlRadius:1.8,desc:'Protects other guardians within 1.8 tiles from Coral Siren attack-range penalties. Multiple auras never stack; a time-locked Sentinel cannot protect. Does not protect itself or remove other penalties.'},
 tidelantern:{name:'Tide Lantern',symbol:'⚓',cost:145,damage:22,range:2.35,interval:1.25,color:'#a7e1df',anchorRadius:1.8,desc:'The hero ignores Undertow Eel movement recovery penalties within 1.8 tiles. Nearby active Lanterns never stack; time-locked Lanterns cannot protect. Does not speed normal recovery or remove Tidal Grasp movement cooldown.'},
 netter:{name:'Thorn Netter',symbol:'⌗',cost:155,damage:28,range:2.3,interval:1.25,color:'#d8b5f6',rushBonus:1.5,netTime:2,desc:'Deals 50% extra damage to actively sprinting ordinary foes, slowing them for two seconds. A direct hit that breaks a Thorn Charger’s first shield prevents its sprint. Does not affect boss sprint mechanics.'},
 warder:{name:'Briar Warder',symbol:'✿',cost:150,damage:18,range:2,interval:1.4,color:'#c6e9a0',warderRadius:1.8,desc:'Nearby other guardians within 1.8 tiles ignore Dusk Binder’s attack-interval penalty. The warder cannot protect itself, multiple auras never stack, and its aura stops while time-locked. It cannot remove time locks.'},
 hunter:{name:'Verdant Hunter',symbol:'❧',cost:145,damage:24,range:2.45,interval:1.1,color:'#a8eac0',supportBonus:1.8,desc:'Deals 80% extra direct damage to ordinary support foes. Starts with Support foes priority, but can use any standard target mode. Bosses receive normal damage.'},
 weaver:{name:'Star Weaver',symbol:'✧',cost:145,damage:15,range:1.85,interval:1.4,color:'#e2bdff',heroAuraRadius:2.0,heroAuraRecovery:1.2,desc:'Attacks nearby enemies and accelerates hero skill recovery by 20% while the hero is within 2 tiles. Multiple Star Weavers do not stack.'}
};
const TOWER_ROLES=Object.freeze({oath:'damage',etcher:'support',opalspear:'damage',
 hunter:'damage',twilight:'damage',gate:'damage',blade:'damage',cinderblade:'damage',glacier:'damage',spirit:'damage',nova:'damage',thunder:'damage',flame:'damage',moon:'damage',phoenix:'damage',
 netter:'control',frost:'control',bell:'control',gale:'control',warder:'support',tidelantern:'support',pearl:'support',beacon:'support',prism:'support',sun:'support',tide:'support',weaver:'support',rift:'control',obsidian:'support',harp:'support',dial:'support',quill:'support',exorcist:'support'
});
const HEROES={
 akira:{name:'Akira',title:'Blazing Sword',symbol:'⚔',color:'#ff9b6b',damage:32,range:1.8,interval:.53,skill:'Dragon Slash',skillDamage:120,cooldown:22,desc:'Burns an area and leaves embers for 4 seconds. A direct guardian hit can burst an ember into up to 3 nearby enemies.'},
 yuki:{name:'Yuki',title:'Winter Oracle',symbol:'❄',color:'#7adfff',damage:22,range:2.4,interval:.85,skill:'Frozen Realm',skillDamage:80,cooldown:25,desc:'Freezes a targeted area. The next guardian hit on each frozen survivor deals 25% more damage.'},
 ren:{name:'Ren',title:'Storm Archer',symbol:'ϟ',color:'#ffe27a',damage:39,range:2.9,interval:.9,skill:'Stormfall',skillDamage:155,cooldown:24,desc:'Pierces shields and armor. Marks survivors for 4 seconds: guardians deal 15% more damage to them.'},
 sora:{name:'Sora',title:'Wind Dancer',symbol:'≋',color:'#a9efbc',damage:29,range:2.2,interval:.68,skill:'Gale Break',skillDamage:105,cooldown:23,desc:'A gust damages a group, slows survivors for 1.4 seconds and pushes ordinary foes back 0.85 tiles. Bosses, Titans and push-resistant foes cannot be pushed.'},
 hana:{name:'Hana',title:'Lotus Conductor',symbol:'✿',color:'#b8ebc8',damage:27,range:2.6,interval:.82,skill:'Lotus Pulse',skillDamage:90,cooldown:24,desc:'Damages a group and halves the remaining attack cooldown of guardians within the targeted area. Does not remove time locks or cast on an empty area.'},
 mira:{name:'Mira',title:'Tide Dancer',symbol:'≈',color:'#95e0f1',damage:28,range:2.4,interval:.72,skill:'Riptide Step',skillDamage:105,cooldown:22,desc:'Damages a targeted group, then refreshes the hero movement cooldown. An empty cast does not spend the skill. Tidal Grasp movement locks cannot be refreshed away.'},
 aiko:{name:'Aiko',title:'Lantern Architect',symbol:'✧',color:'#efbec6',damage:25,range:2.35,interval:.78,skill:'Beacon Weave',skillDamage:82,cooldown:24,desc:'Damages enemies in a target area, then grants guardians inside that area 20% extra attack range for 4 seconds. Auras and time locks are unchanged; an empty cast costs nothing.'}
};
const BIND_RADIUS=1.45,BIND_INTERVAL=1.25;
const binding=e=>e.type==='binder'&&e.hp>0&&!(e.freeze>0)&&!(e.burn>0)&&!(e.sealMuted>0);
const WARD_RADIUS=1.6,WARD_REDUCTION=.30,MIRROR_REDUCTION=.45,HOUND_SURGE=1.5;
const opalWarded=e=>e.type==='opal'&&e.hp>0&&!e.opalWardSpent;
const houndSurging=e=>e.type==='hound'&&e.hp>0&&e.hp<=e.maxHp*.5&&!(e.slow>0)&&!(e.freeze>0);
const repairBlocked=e=>e.hp>0&&e.repairBlock>0;
const shellRecharging=e=>e.type==='scarab'&&e.hp>0&&e.shield<e.maxShield&&!repairBlocked(e)&&!(e.shellDelay>0)&&!(e.burn>0);
const COURIER_HASTE=1.25,COURIER_DURATION=2.4,COURIER_RADIUS=1.5;
const ENEMIES={
 phantom:{name:'Phantom',hp:145,speed:1.65,bounty:36,color:'#b3aaff',symbol:'◇',leak:2,slowResist:.85},
 titan:{name:'Titan',hp:340,speed:.55,bounty:65,color:'#e7a36d',symbol:'⬢',leak:3,armor:.55,shield:90},
 scout:{name:'Shadow',hp:35,speed:1.12,bounty:12,color:'#e299ff',symbol:'◆',leak:1},
 swift:{name:'Wisp',hp:27,speed:1.85,bounty:11,color:'#8de8ff',symbol:'✧',leak:1},
 armor:{name:'Oni',hp:112,speed:.70,bounty:24,color:'#ff9b82',symbol:'▲',leak:2,armor:.38},
 shield:{name:'Sentinel',hp:88,speed:.9,bounty:26,color:'#93f1ca',symbol:'⬡',leak:2,shield:55},
 healer:{name:'Shaman',hp:72,speed:.96,bounty:28,color:'#c4ed8a',symbol:'✚',leak:2,heal:true},
 wraith:{name:'Wraith',hp:92,speed:1.38,bounty:31,color:'#d4baf8',symbol:'◈',leak:2,slowResist:.55},
 warden:{name:'Lantern Warden',hp:99,speed:1.03,bounty:29,color:'#ffc872',symbol:'✺',leak:2},
 husk:{name:'Mirror Husk',hp:108,speed:.82,bounty:30,color:'#fa9ee3',symbol:'⬙',leak:2},
 splinter:{name:'Mirror Splinter',hp:19,speed:1.55,bounty:0,color:'#ffc7f0',symbol:'⋄',leak:1},
 empress:{name:'Mirror Empress',hp:650,speed:.53,bounty:200,color:'#aaf5ff',symbol:'♕',leak:5,armor:.12},
 reflection:{name:'Crown Reflection',hp:95,speed:.92,bounty:0,color:'#c9ffff',symbol:'◈',leak:1},
 hound:{name:'Ash Hound',hp:82,speed:1.12,bounty:25,color:'#ffad65',symbol:'»',leak:2},
 rime:{name:'Rime Shell',hp:165,speed:.88,bounty:42,color:'#c0e8ff',symbol:'❄',leak:2},
 lattice:{name:'Lattice Sentinel',hp:118,speed:.96,bounty:38,color:'#92e8c8',symbol:'⬢',leak:2},
 devourer:{name:'Lantern Devourer',hp:225,speed:1.02,bounty:65,color:'#edb6ef',symbol:'◒',leak:2},
 opal:{name:'Opal Manta',hp:220,speed:1.24,bounty:62,color:'#b7d7f7',symbol:'◇',leak:2},
 siren:{name:'Coral Siren',hp:195,speed:.92,bounty:59,color:'#f6a9bf',symbol:'♫',leak:2},
 undertow:{name:'Undertow Eel',hp:185,speed:1.04,bounty:56,color:'#83cff1',symbol:'↝',leak:2},
 thorncharger:{name:'Thorn Charger',hp:210,speed:.88,bounty:57,color:'#b9e79a',symbol:'➤',leak:2,shield:60},
 briar:{name:'Briar Herald',hp:205,speed:.84,bounty:58,color:'#c7e39b',symbol:'❈',leak:2},
 purifier:{name:'Dawn Purifier',hp:185,speed:.88,bounty:54,color:'#a9e5d9',symbol:'✽',leak:2},
 stalker:{name:'Phase Stalker',hp:175,speed:1.3,bounty:46,color:'#c6adff',symbol:'◐',leak:2},
 ram:{name:'Bastion Ram',hp:205,speed:.68,bounty:50,color:'#f4c987',symbol:'♜',leak:2,shield:95},
 glassmender:{name:'Glass Mender',hp:152,speed:.90,bounty:48,color:'#a9e4bc',symbol:'✙',leak:2},
 nullscribe:{name:'Null Scribe',hp:135,speed:.94,bounty:44,color:'#b7c7f7',symbol:'⊗',leak:2},
 ink:{name:'Ink Shade',hp:145,speed:1.08,bounty:45,color:'#b8b1fa',symbol:'▧',leak:2},
 hourglass:{name:'Hourglass Sprite',hp:98,speed:1.25,bounty:34,color:'#ffe6a6',symbol:'⌛',leak:2},
 cog:{name:'Cog Revenant',hp:155,speed:.91,bounty:43,color:'#f0c38e',symbol:'⚙',leak:2},
 anchor:{name:'Anchor Sentinel',hp:130,speed:.76,bounty:40,color:'#9bdadf',symbol:'⚓',leak:2,shield:75},
 leech:{name:'Rune Leech',hp:102,speed:1.02,bounty:34,color:'#b4a7ef',symbol:'⌁',leak:2},
 moth:{name:'Astral Moth',hp:118,speed:1.33,bounty:37,color:'#d7c3ff',symbol:'✣',leak:2},
 cinder:{name:'Cinder Carapace',hp:116,speed:.78,bounty:35,color:'#ff9e68',symbol:'⬟',leak:2,shield:65},
 scarab:{name:'Jade Scarab',hp:105,speed:.82,bounty:33,color:'#91e9af',symbol:'⬡',leak:2,shield:70},
 binder:{name:'Dusk Binder',hp:92,speed:.94,bounty:32,color:'#d0b0ff',symbol:'☍',leak:2},
 courier:{name:'Mist Courier',hp:80,speed:1.16,bounty:31,color:'#8cf1e7',symbol:'➶',leak:2},
 prismoracle:{name:'Prism Oracle',hp:1980,speed:.40,bounty:510,color:'#e5b8f3',symbol:'✺',leak:5,armor:.18},
 sphinx:{name:'Opal Sphinx',hp:1830,speed:.41,bounty:480,color:'#cbbbf8',symbol:'♜',leak:5,armor:.19},
 reefking:{name:'Reef King',hp:1720,speed:.42,bounty:450,color:'#ffb9d6',symbol:'♚',leak:5,armor:.18},
 leviathan:{name:'Abyssal Leviathan',hp:1580,speed:.43,bounty:420,color:'#7fe3e4',symbol:'≈',leak:5,armor:.18},
 briarqueen:{name:'Briar Queen',hp:1450,speed:.42,bounty:390,color:'#d2ec9b',symbol:'♛',leak:5,armor:.18},
 lunar:{name:'Lunar Gatekeeper',hp:1320,speed:.43,bounty:370,color:'#cbd7ff',symbol:'☽',leak:5,armor:.18},
 solar:{name:'Solar Colossus',hp:1200,speed:.42,bounty:350,color:'#ffd49b',symbol:'☀',leak:5,armor:.17},
 glassharbinger:{name:'Glass Harbinger',hp:1120,speed:.43,bounty:335,color:'#e4a8eb',symbol:'◇',leak:5,armor:.16},
 rimedragon:{name:'Rime Dragon',hp:1050,speed:.44,bounty:320,color:'#b9deff',symbol:'◈',leak:5,armor:.15},
 monarch:{name:'Frostspire Monarch',hp:980,speed:.45,bounty:300,color:'#a9fff1',symbol:'❖',leak:5,armor:.16},
 archivist:{name:'The Archivist',hp:910,speed:.46,bounty:280,color:'#cfd4ff',symbol:'▤',leak:5,armor:.15},
 chronarch:{name:'The Chronarch',hp:850,speed:.47,bounty:260,color:'#ffd191',symbol:'⌛',leak:5,armor:.14},
 matriarch:{name:'Astral Matriarch',hp:780,speed:.48,bounty:240,color:'#d9b7ff',symbol:'♝',leak:5,armor:.13},
 regent:{name:'Mist Regent',hp:735,speed:.50,bounty:220,color:'#b9e1ed',symbol:'♖',leak:5,armor:.13},
 sovereign:{name:'Jade Sovereign',hp:690,speed:.50,bounty:215,color:'#d7ed9d',symbol:'♔',leak:5,armor:.14},
 tempest:{name:'Tempest King',hp:720,speed:.52,bounty:210,color:'#a2f5d0',symbol:'♜',leak:5,armor:.16},
 boss:{name:'Void Lord',hp:760,speed:.49,bounty:200,color:'#ff547c',symbol:'♛',leak:5,armor:.20}
};
const isBoss=type=>type==='boss'||type==='empress'||type==='tempest'||type==='sovereign'||type==='regent'||type==='matriarch'||type==='chronarch'||type==='archivist'||type==='monarch'||type==='rimedragon'||type==='glassharbinger'||type==='solar'||type==='lunar'||type==='briarqueen'||type==='leviathan'||type==='reefking'||type==='sphinx'||type==='prismoracle';
const BOSS_CHARGE_FIELDS={prismoracle:'oracleCharge',sphinx:'sphinxCharge',reefking:'reefCharge',leviathan:'abyssCharge',briarqueen:'briarCharge',lunar:'lunarCharge',solar:'solarCharge',glassharbinger:'glassCharge',rimedragon:'dragonCharge',monarch:'crystalCharge',archivist:'studyCharge',chronarch:'timeCharge',matriarch:'astralCharge',regent:'mistCharge',sovereign:'jadeCharge',tempest:'tempestCharge',boss:'eclipseCharge'};
const bossCharging=e=>isBoss(e.type)&&e.hp>0&&(e[BOSS_CHARGE_FIELDS[e.type]]||0)>0;
const CHRONO_RADIUS=2.4,CHRONO_LOCK_TIME=2.2;
const hourglassCharging=e=>e.type==='hourglass'&&e.hp>0&&!(e.hourDash>0)&&(e.hourCycle||0)>=3.2&&!(e.slow>0)&&!(e.freeze>0);
const thornSurging=e=>e.type==='thorncharger'&&e.hp>0&&e.thornDash>0&&!(e.slow>0)&&!(e.freeze>0)&&!(e.shield>0);
const hourglassSurging=e=>e.type==='hourglass'&&e.hp>0&&e.hourDash>0&&!(e.slow>0)&&!(e.freeze>0);
const rushEnemy=e=>e.hp>0&&!isBoss(e.type)&&(houndSurging(e)||hourglassSurging(e)||thornSurging(e));
function registerChronoHit(e,source,dealt){if(e.type==='chronarch'&&e.timeCharge>0&&dealt>0&&source!==undefined){e.timeSources=e.timeSources||[];if(!e.timeSources.includes(source))e.timeSources.push(source);}}
const scribeMarked=e=>e.hp>0&&e.scribeTime>0;
const etcherMarked=e=>e.hp>0&&e.etcherTime>0;
const harpMarked=e=>e.hp>0&&e.harpTime>0;
function harmonicMultiplier(e,source){if(!harpMarked(e)||source===undefined||source===e.harpSource)return 1;e.harpTime=0;return TOWERS.harp.harmonicBonus;}
const cogGuarded=e=>e.type==='cog'&&e.hp>0&&e.cogGuarded===true;
const sealMuted=e=>e.hp>0&&e.sealMuted>0;
const glassPulsing=e=>e.type==='glassmender'&&e.hp>0&&e.glassPulse>0;
const purifierPulsing=e=>e.type==='purifier'&&e.hp>0&&e.purifierPulse>0;
const devourerPulsing=e=>e.type==='devourer'&&e.hp>0&&e.devourerPulse>0;
const nullPulsing=e=>e.type==='nullscribe'&&e.hp>0&&e.nullPulse>0;
const inkVeiled=e=>e.type==='ink'&&e.hp>0&&(e.inkHits||0)<2;
function registerHeroHit(s,e,dealt){if(e.type==='archivist'&&e.studyCharge>0&&dealt>0)e.studyHits=(e.studyHits||0)+1;if(inkVeiled(e)&&dealt>0){e.inkHits=(e.inkHits||0)+1;if(!inkVeiled(e))effect(s,{to:point(s,e),kind:'wardMuted',color:'#e5d8ff',ttl:.45,radius:.7});}}
function guardianHitMultiplier(e,source){if(inkVeiled(e))return .60;if(e.type!=='cog')return 1;const repeated=e.cogSource===source&&source!==undefined;e.cogSource=source;e.cogGuarded=repeated;return repeated?.65:1;}
const anchored=e=>e.type==='anchor'&&e.hp>0&&e.shield>0;
const canPush=e=>e.hp>0&&!isBoss(e.type)&&e.type!=='titan'&&!anchored(e)&&!(e.pushGuard>0)&&e.progress>0;
const BUILD_TERRAIN={
 perch:{name:'Sakura Perch',symbol:'◇',label:'+0.35 range',color:'#ffc5e3',range:.35},
 lantern:{name:'Moon Lantern',symbol:'☾',label:'15% shorter attack cooldown',color:'#b9d6ff',interval:.85},
 breaker:{name:'Wardbreaker Seal',symbol:'✶',label:'+25% guardian damage against shields',color:'#d2b4ff',shieldMultiplier:1.25},
 relay:{name:'Gear Relay',symbol:'⚙',label:'+25% guardian damage with hero within 2 tiles',color:'#f8ca89',heroRadius:2,heroDamage:1.25},
 resonance:{name:'Resonance Dock',symbol:'◎',label:'+0.30 area radius (Nova, Lotus, Tide, Phoenix)',color:'#7ce8ec',splash:.3}
};
const PATH_TERRAIN={
 rush:{name:'Crimson Current',symbol:'»',label:'+18% enemy speed on this stretch',color:'#ffd1a1',speed:1.18},
 thaw:{name:'Thaw Vents',symbol:'♨',label:'Terrain slow resistance is disabled on this stretch',color:'#ffbfcf',ignoreIceResistance:true},
 ember:{name:'Ember Rift',symbol:'✹',label:'+50% burn damage on this stretch',color:'#ffb277',burnMultiplier:1.5},
 script:{name:'Scriptorium Sigil',symbol:'▤',label:'+30% basic hero attack damage while standing here',color:'#e6deff',heroAttack:1.3},
 aurora:{name:'Aurora Well',symbol:'✧',label:'Hero skill recovers 25% faster while standing here',color:'#a3f0df',heroRecovery:1.25}
};
const MAPS=[
 {name:'Sakura Gate',subtitle:'Spring garden',color:'#db85b4',ground:'#343f3a',road:'#bf9b93',theme:'sakura',buildTerrain:{kind:'perch',cells:[12,44,47]},points:[[0,2],[3,2],[3,5],[6,5],[6,1],[9,1]],scale:1,waves:10,gold:245},
 {name:'Moon District',subtitle:'Lantern-lit city',color:'#95b8ff',ground:'#26364c',road:'#777f9b',theme:'moon',buildTerrain:{kind:'lantern',cells:[23,46,52]},points:[[0,1],[4,1],[4,4],[1,4],[1,6],[7,6],[7,3],[9,3]],scale:1.23,waves:10,gold:280},
 {name:'Crimson Shrine',subtitle:'Sacred crossing',color:'#ffa37b',ground:'#543332',road:'#b88c69',theme:'crimson',pathTerrain:{kind:'rush',cells:[25,35,45]},points:[[0,5],[2,5],[2,1],[5,1],[5,6],[8,6],[8,2],[9,2]],scale:1.45,waves:10,gold:320},
 {name:'Frozen Peaks',subtitle:'Glacial fortress · chill resistance',color:'#91e9ff',ground:'#28465a',road:'#a5c4d4',theme:'ice',pathTerrain:{kind:'thaw',cells:[22,32,42]},points:[[0,1],[2,1],[2,6],[5,6],[5,2],[7,2],[7,5],[9,5]],scale:1.64,waves:12,gold:345},
 {name:'Spirit Forest',subtitle:'Bewitched woodland · regeneration',color:'#9ef1b8',ground:'#20483e',road:'#8ab3a4',theme:'forest',burnStopsRegen:true,points:[[0,6],[3,6],[3,2],[6,2],[6,6],[8,6],[8,1],[9,1]],scale:1.82,waves:12,gold:375},
 {name:'Void Citadel',subtitle:'The shadow throne · elite shields',color:'#d2a2ff',ground:'#352548',road:'#806a97',theme:'void',buildTerrain:{kind:'breaker',cells:[24,45,57]},points:[[0,1],[3,1],[3,6],[6,6],[6,1],[8,1],[8,5],[9,5]],scale:2.05,waves:15,gold:420}
,
{"name":"Neon Harbor","subtitle":"Cyberpunk waterfront","color":"#73e5ff","ground":"#25384b","road":"#647e98","theme":"moon","buildTerrain":{"kind":"resonance","cells":[21,24,46]},"points":[[0,3],[2,3],[2,1],[5,1],[5,5],[8,5],[8,2],[9,2]],"scale":2.15,"waves":15,"gold":460},
{"name":"Ashen Temple","subtitle":"Ember sanctuary","color":"#ff9270","ground":"#49302e","road":"#a87962","theme":"crimson","pathTerrain":{"kind":"ember","cells":[42,24,47]},"points":[[0,6],[2,6],[2,2],[4,2],[4,5],[7,5],[7,1],[9,1]],"scale":2.25,"waves":15,"gold":490},
{"name":"Jade Labyrinth","subtitle":"Ancient woodland","color":"#83edba","ground":"#23463d","road":"#779d89","theme":"forest","points":[[0,1],[1,1],[1,6],[4,6],[4,2],[7,2],[7,5],[9,5]],"scale":2.35,"waves":16,"gold":520},
{"name":"Crystal Abyss","subtitle":"Frozen ruins","color":"#a5caff","ground":"#293950","road":"#8198bd","theme":"ice","points":[[0,4],[3,4],[3,1],[6,1],[6,6],[8,6],[8,3],[9,3]],"scale":2.45,"waves":16,"gold":550},
{"name":"Scarlet Skyline","subtitle":"Midnight metropolis","color":"#ff759d","ground":"#3b2944","road":"#99718e","theme":"moon","points":[[0,2],[2,2],[2,6],[5,6],[5,1],[8,1],[8,4],[9,4]],"scale":2.55,"waves":18,"gold":580},
{"name":"Eclipse Throne","subtitle":"Shadow throne","color":"#e0aaff","ground":"#332344","road":"#88699d","theme":"void","points":[[0,5],[1,5],[1,1],[4,1],[4,6],[7,6],[7,2],[9,2]],"scale":2.7,"waves":20,"gold":620},
{"name":"Aurora Observatory","subtitle":"Beyond Eclipse · polar lights","color":"#a6f0d3","ground":"#29444d","road":"#6d9aab","theme":"ice","buildTerrain":{"kind":"resonance","cells":[23,45,75]},"pathTerrain":{"kind":"aurora","cells":[11,52,36]},"points":[[0,4],[1,4],[1,1],[4,1],[4,3],[2,3],[2,6],[6,6],[6,1],[8,1],[8,5],[9,5]],"scale":2.8,"waves":22,"gold":670},
{name:"Clockwork Bastion",subtitle:"Brass labyrinth · hero relays",color:"#f2c68a",ground:"#403647",road:"#9c7d68",theme:"moon",buildTerrain:{kind:"relay",cells:[23,46,75]},points:[[0,5],[2,5],[2,1],[5,1],[5,4],[3,4],[3,6],[8,6],[8,2],[9,2]],scale:2.9,waves:24,gold:720},
{name:"Celestial Archive",subtitle:"Moonlit library · hero sigils",color:"#c5c9ff",ground:"#333951",road:"#727fa5",theme:"void",pathTerrain:{kind:"script",cells:[22,34,66]},points:[[0,1],[2,1],[2,5],[4,5],[4,2],[6,2],[6,6],[8,6],[8,3],[9,3]],scale:3.0,waves:26,gold:760},
{name:"Frostspire Citadel",subtitle:"Glacial palace · thaw vents",color:"#9ce8e0",ground:"#244b59",road:"#82b3c7",theme:"ice",pathTerrain:{kind:"thaw",cells:[32,44,36]},buildTerrain:{kind:"resonance",cells:[33,45,27]},points:[[0,6],[2,6],[2,2],[4,2],[4,5],[6,5],[6,1],[8,1],[8,4],[9,4]],scale:3.1,waves:28,gold:800},
{name:"Emberglass Palace",subtitle:"Molten glass · ember rifts and breaker tiles",color:"#ffc38e",ground:"#543d4b",road:"#c69789",theme:"crimson",pathTerrain:{kind:"ember",cells:[61,34,46]},buildTerrain:{kind:"breaker",cells:[32,35,57]},points:[[0,3],[1,3],[1,6],[4,6],[4,1],[7,1],[7,4],[5,4],[5,6],[8,6],[8,2],[9,2]],scale:3.18,waves:30,gold:850},
{name:"Prismforge Bastion",subtitle:"Prismatic keep · breaker tiles and hero sigils",color:"#d7b6ff",ground:"#383951",road:"#978cb4",theme:"moon",pathTerrain:{kind:"script",cells:[32,35,17]},buildTerrain:{kind:"breaker",cells:[24,44,56]},points:[[0,2],[2,2],[2,6],[5,6],[5,3],[3,3],[3,1],[7,1],[7,5],[9,5]],scale:3.25,waves:32,gold:900},
{name:"Dawnwatch Keep",subtitle:"Golden seawall · hero relays and recovery wells",color:"#ffd49b",ground:"#494357",road:"#bea58f",theme:"moon",pathTerrain:{kind:"aurora",cells:[42,35,37]},buildTerrain:{kind:"relay",cells:[24,46,28]},points:[[0,4],[2,4],[2,1],[5,1],[5,6],[3,6],[3,7],[7,7],[7,3],[9,3]],scale:3.32,waves:34,gold:970},
{name:"Lunarglass Observatory",subtitle:"Moonlit observatory · lanterns and recovery wells",color:"#cbd7ff",ground:"#353951",road:"#9296b9",theme:"moon",pathTerrain:{kind:"aurora",cells:[21,34,66]},buildTerrain:{kind:"lantern",cells:[23,57,28]},points:[[0,1],[1,1],[1,5],[4,5],[4,2],[6,2],[6,6],[8,6],[8,3],[9,3]],scale:3.4,waves:36,gold:1030},
{name:"Briar Crown Garden",subtitle:"Ancient crown garden · elevated defense and hero sigils",color:"#d2ec9b",ground:"#233f36",road:"#b1a981",theme:"forest",burnStopsRegen:true,buildTerrain:{kind:"perch",cells:[24,46,55]},pathTerrain:{kind:"script",cells:[22,45,37]},points:[[0,3],[2,3],[2,1],[5,1],[5,4],[3,4],[3,6],[7,6],[7,2],[9,2]],scale:3.48,waves:38,gold:1150},
{name:"Abyssal Harbor",subtitle:"Sunken harbor · resonance docks and recovery wells",color:"#7fe3e4",ground:"#213e4b",road:"#719da7",theme:"moon",buildTerrain:{kind:"resonance",cells:[23,45,57]},pathTerrain:{kind:"aurora",cells:[31,44,36]},points:[[0,6],[1,6],[1,1],[4,1],[4,4],[2,4],[2,6],[6,6],[6,2],[8,2],[8,5],[9,5]],scale:3.55,waves:40,gold:1250},
{name:"Coral Sanctum",subtitle:"Pearl citadel · breaker platforms and hero recovery wells",color:"#ffb9d6",ground:"#433a56",road:"#b78ea6",theme:"moon",buildTerrain:{kind:"breaker",cells:[22,45,57]},pathTerrain:{kind:"aurora",cells:[21,63,36]},points:[[0,5],[1,5],[1,1],[4,1],[4,3],[3,3],[3,6],[6,6],[6,2],[8,2],[8,5],[9,5]],scale:3.62,waves:42,gold:1420},
{name:"Opal Cathedral",subtitle:"Moonstone cathedral · lantern platforms and hero sigils",color:"#d6c2fa",ground:"#3d3b5d",road:"#a99ab9",theme:"moon",buildTerrain:{kind:"lantern",cells:[22,46,66]},pathTerrain:{kind:"script",cells:[31,35,47]},points:[[0,2],[1,2],[1,6],[3,6],[3,1],[5,1],[5,5],[7,5],[7,1],[8,1],[8,4],[9,4]],scale:3.7,waves:44,gold:1800},
{name:"Threefold Citadel",subtitle:"Prismatic citadel · gear relays and hero recovery wells",color:"#efc2f3",ground:"#493951",road:"#b99dbb",theme:"moon",buildTerrain:{kind:"relay",cells:[22,24,26]},pathTerrain:{kind:"aurora",cells:[31,45,67]},points:[[0,6],[1,6],[1,1],[3,1],[3,6],[5,6],[5,1],[7,1],[7,6],[9,6],[9,3]],scale:3.78,waves:46,gold:2050}
];
const DIFFICULTIES={normal:{name:'Story',hp:1,speed:1,lives:15,gold:1},hard:{name:'Elite',hp:1.55,speed:1.13,lives:12,gold:.96},nightmare:{name:'Nightmare',hp:2.15,speed:1.26,lives:10,gold:.94}};
const RELICS={
 fury:{name:'Crimson Pact',desc:'+15% tower damage',symbol:'⚔',color:'#ff9b6b'},
 haste:{name:'Storm Sigil',desc:'Towers attack 12% faster',symbol:'ϟ',color:'#ffe27a'},
 reach:{name:'Far Sight',desc:'+0.35 tower range',symbol:'✦',color:'#f7a8da'},
 bounty:{name:'Golden Charm',desc:'+18% enemy gold',symbol:'◆',color:'#ffd273'},
 ward:{name:'Lotus Ward',desc:'Restore 4 shrine lives',symbol:'✿',color:'#9ef1b8'},
 hero:{name:'Spirit Bond',desc:'+20% hero damage',symbol:'◇',color:'#91e9ff'}
};
const TALENTS={power:{name:'Warrior Training',desc:'+6% tower damage per rank',max:3},wealth:{name:'Treasure Chest',desc:'+20 starting gold per rank',max:3},sanctuary:{name:'Shrine Blessing',desc:'+1 maximum life per rank',max:3}};
function route(points){const cells=[points[0].slice()];for(let i=1;i<points.length;i++){let [x,y]=cells.at(-1),[tx,ty]=points[i];while(x!==tx||y!==ty){x+=Math.sign(tx-x);y+=Math.sign(ty-y);cells.push([x,y]);}}return cells;}
const pathFor=i=>route(MAPS[i].points);
function modifier(w,total){return w===total?{name:'BOSS ESCORT',desc:'Final boss with elite escort',hp:1.08,speed:1.03}:w%5===0?{name:'IRON LEGION',desc:'Enemies gain 20% health',hp:1.2,speed:1}:w%4===0?{name:'SHADOW RUSH',desc:'Enemies move 18% faster',hp:1,speed:1.18}:{name:'STANDARD',desc:'Mixed enemy formation',hp:1,speed:1};}
const xy=cell=>({x:cell%COLS+.5,y:Math.floor(cell/COLS)+.5});
const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
const validCell=cell=>Number.isInteger(cell)&&cell>=0&&cell<COLS*ROWS;
const boundedRank=(n,max=3)=>Math.max(0,Math.min(max,Math.floor(Number(n)||0)));
function create(map=0,opts={}){
 const mode=['survival','practice'].includes(opts.mode)?opts.mode:'campaign';
 const scenario=mode==='practice'?practiceScenario(opts.scenario):null;
 const fixedKit=mode==='practice'&&opts.fixedKit===true;
 if(fixedKit){
  const drill=PRACTICE_SCENARIOS[scenario];
  map=drill.map;
  opts={difficulty:opts.difficulty,hero:drill.hero};
 }
 if(!Number.isInteger(map)||!MAPS[map])throw Error('Unknown battlefield');
 const m=MAPS[map],path=pathFor(map),difficulty=DIFFICULTIES[opts.difficulty]?opts.difficulty:'normal',d=DIFFICULTIES[difficulty];
 const talent=Object.fromEntries(Object.keys(TALENTS).map(k=>[k,boundedRank(opts.talents?.[k])]));
 const hp=d.lives+talent.sanctuary,hero=HEROES[opts.hero]?{type:opts.hero,cell:path[Math.floor(path.length*.5)][1]*COLS+path[Math.floor(path.length*.5)][0],xp:0,level:1,rank:Math.max(1,Math.min(20,Math.floor(Number(opts.rank)||1))),gear:Math.max(0,Math.min(4,Math.floor(Number(opts.gear)||0))),loot:Math.max(0,Math.min(15,Math.floor(Number(opts.loot)||0))),skills:Object.fromEntries(['attack','magic','support'].map(k=>[k,Math.max(0,Math.min(5,Math.floor(Number(opts.skills?.[k])||0)))])),cooldown:0,skillCd:0,moveCd:0}:null;
 return {map,path,pathSet:new Set(path.map(([x,y])=>y*COLS+x)),towers:[],enemies:[],effects:[],echoes:[],gold:(mode==='practice'?PRACTICE_SCENARIOS[scenario].gold:Math.round(m.gold*d.gold))+talent.wealth*20,lives:hp,maxLives:hp,wave:0,mode,totalWaves:mode==='survival'?Number.MAX_SAFE_INTEGER:mode==='practice'?3:m.waves,difficulty,talent,hero,...(scenario?{scenario,fixedKit,practiceStats:{openingLeaks:0,sentinels:0,shamans:0,sales:0,empresses:0,reflectionLeaks:0,houndsPushed:0,tempestGrounded:0,tempestDefeated:0,scarabs:0,sunScarabs:0,jadeRituals:0,sovereigns:0,binders:0,moonStrikes:0,couriers:0,quietCouriers:0,regents:0,veilsBroken:0,cinders:0,cinderBurns:0,matriarchs:0,constellationsBroken:0,leeches:0,weaverTime:0,windHounds:0,soraHounds:0,anchors:0,riftAnchors:0,chronarchs:0,timeLocksBroken:0,hourglasses:0,hourStopped:0,archivists:0,archiveSealsBroken:0,monarchs:0,crystalWardsBroken:0,chilledLattice:0,burningRime:0,rimeBreathsBroken:0,rimeDragons:0,glassRepairsBlocked:0,glassHarbingers:0,glassRituals:0,gateRams:0,solarBosses:0,solarSurgesStopped:0,lunarBosses:0,lunarShroudsStopped:0,twilightHits:0,stalkersRevealed:0,hanaAccelerated:0,miraRefreshes:0,pearlProtectedTime:0,oathChargeHits:0,aikoExtendedHits:0,etcherSkills:0,opalEtched:0,opalspearHits:0,thornStopped:0,undertowProtectedTime:0,abyssGraspsStopped:0,leviathanDefeated:0,reefChoruses:0,reefKingDefeated:0,sphinxRiddles:0,sphinxDefeated:0,oracleRites:0,oracleDefeated:0,briarStopped:0,briarQueenDefeated:0,briarCrownStopped:0,nullScribes:0,frozenScribes:0},practiceReports:[]}:{}),relics:[],relicChoices:[],relicAwarded:[],phase:'build',spawnQueue:[],spawnTimer:0,kills:0,elapsed:0,nextId:1,paused:false,speed:1,notice:'Build guardians, position your hero, then launch the wave.'};
}
function buildTerrainAt(s,cell){
 const terrain=MAPS[s?.map]?.buildTerrain;
 return terrain?.cells.includes(cell)?BUILD_TERRAIN[terrain.kind]:null;
}
function pathTerrainAt(s,cell){
 const terrain=MAPS[s?.map]?.pathTerrain;
 return terrain?.cells.includes(cell)?PATH_TERRAIN[terrain.kind]:null;
}
function activePathTerrain(s,progress){
 const tile=s.path[Math.floor(progress)];
 return tile?pathTerrainAt(s,tile[1]*COLS+tile[0]):null;
}
const countRelic=(s,key)=>s?.relics?.filter(x=>x===key).length||0;
function auraSource(s,t){
 if(!validCell(t.cell)||t.type==='sun')return null;
 const p=xy(t.cell);return s?.towers?.find(a=>a.type==='sun'&&dist(p,xy(a.cell))<=TOWERS.sun.auraRadius)||null;
}
function warderSource(s,t){
 if(!validCell(t.cell))return null;
 const p=xy(t.cell);return s?.towers?.find(a=>a!==t&&a.type==='warder'&&!(a.timeLock>0)&&dist(p,xy(a.cell))<=TOWERS.warder.warderRadius)||null;
}
function rawBinderSource(s,t){
 if(!validCell(t.cell))return null;
 const p=xy(t.cell);return s?.enemies?.find(e=>binding(e)&&dist(p,point(s,e))<=BIND_RADIUS)||null;
}
function binderSource(s,t){return warderSource(s,t)?null:rawBinderSource(s,t);}
const SIREN_RADIUS=1.6,SIREN_RANGE_FACTOR=.75;
const sirenActive=e=>e.type==='siren'&&e.hp>0&&!(e.freeze>0)&&!(e.sealMuted>0);
function pearlSource(s,t){if(!validCell(t.cell))return null;const p=xy(t.cell);return s?.towers?.find(a=>a!==t&&a.cell!==t.cell&&a.type==='pearl'&&!(a.timeLock>0)&&dist(p,xy(a.cell))<=TOWERS.pearl.pearlRadius)||null;}
function sirenSource(s,t){if(!validCell(t.cell))return null;const p=xy(t.cell),source=s?.enemies?.find(e=>sirenActive(e)&&dist(p,point(s,e))<=SIREN_RADIUS);return source&&!pearlSource(s,t)?source:null;}

function heroRelayCountAt(s,heroCell){if(!s?.hero||!validCell(heroCell))return 0;return s.towers.filter(t=>{const terrain=buildTerrainAt(s,t.cell);return terrain?.heroDamage&&dist(xy(heroCell),xy(t.cell))<=terrain.heroRadius;}).length;}
function relayActive(s,cell){const terrain=buildTerrainAt(s,cell);return !!(terrain?.heroDamage&&s?.hero&&dist(xy(cell),xy(s.hero.cell))<=terrain.heroRadius);}
function stats(t,s=null){
 const b=TOWERS[t.type],l=t.level||1,focus=t.spec==='focus',spread=t.spec==='spread',terrain=buildTerrainAt(s,t.cell);
 return {...b,damage:Math.round(b.damage*(1+.63*(l-1))*(focus?1.32:1)*(1+.15*countRelic(s,'fury')+.06*(s?.talent.power||0))*(relayActive(s,t.cell)?terrain.heroDamage:1)),range:(b.range+.20*(l-1)+(spread?.4:0)+.35*countRelic(s,'reach')+(terrain?.range||0))*(sirenSource(s,t)?SIREN_RANGE_FACTOR:1)*(t.aikoRange>0?1.2:1),interval:b.interval*Math.pow(.90,l-1)*(focus?.95:spread?.88:1)*Math.pow(.88,countRelic(s,'haste'))*(terrain?.interval||1)*(auraSource(s,t)?TOWERS.sun.auraInterval:1)*(binderSource(s,t)?BIND_INTERVAL:1),shieldMultiplier:(b.shieldMultiplier||1)*(terrain?.shieldMultiplier||1),splash:(b.fireRadius?(spread?1.35:b.fireRadius):b.tideRadius?(spread?1.35:b.tideRadius):b.echoRadius?(spread?1.5:b.echoRadius):spread?1.32:.9)+(['nova','bell','tide','phoenix'].includes(t.type)?(terrain?.splash||0):0),pierce:focus?.8:t.type==='spirit'?.65:0};
}
const towerAt=(s,cell)=>s.towers.find(t=>t.cell===cell);
const upgradeCost=t=>Math.round(TOWERS[t.type].cost*[0,.8,1.3,1.8,2.3][t.level]);
const maxLevel=t=>t.spec?5:3;
function routeCoverage(s){
 const ranges=s.towers.map(t=>({origin:xy(t.cell),range:stats(t,s).range}));
 return s.path.map(([x,y])=>{
  const center={x:x+.5,y:y+.5};
  return {cell:y*COLS+x,count:ranges.reduce((n,t)=>n+Number(dist(center,t.origin)<=t.range),0)};
 });
}
function deploymentPlan(s,type,cell){
 if(s.phase!=='build'||!Object.hasOwn(TOWERS,type)||!validCell(cell)||s.pathSet.has(cell)||towerAt(s,cell))return null;
 const kind=TOWERS[type],origin=xy(cell),{range,interval,splash,damage}=stats({type,level:1,cell},s);
 const covered=s.path.filter(([x,y])=>dist(origin,{x:x+.5,y:y+.5})<=range);
 const anchorAura=type==='tidelantern'&&s.hero?{cell:s.hero.cell,inRange:dist(origin,xy(s.hero.cell))<=kind.anchorRadius,already:!!heroAnchorSource(s),radius:kind.anchorRadius}:null;
 const heroAura=type==='weaver'&&s.hero?{cell:s.hero.cell,inRange:dist(origin,xy(s.hero.cell))<=kind.heroAuraRadius,already:!!heroWeaverSource(s)}:null;
 const revealTiles=type==='beacon'?s.path.filter(([x,y])=>dist(origin,{x:x+.5,y:y+.5})<=kind.revealRadius):null;
 const newRevealTiles=revealTiles?revealTiles.filter(([x,y])=>!s.towers.some(t=>t.type==='beacon'&&dist(xy(t.cell),{x:x+.5,y:y+.5})<=kind.revealRadius)):null;
 const gateTiles=type==='gate'?covered.filter(tile=>s.path.indexOf(tile)>=s.path.length-4):null;
 const pearlAura=type==='pearl'?s.towers.filter(t=>dist(origin,xy(t.cell))<=kind.pearlRadius).map(t=>({cell:t.cell,already:!!pearlSource(s,t)})):null;
 const wardAura=type==='warder'?s.towers.filter(t=>dist(origin,xy(t.cell))<=kind.warderRadius).map(t=>({cell:t.cell,already:!!warderSource(s,t)})):null;
 const markPartner=type==='opalspear'?'etcher':type==='etcher'?'opalspear':null;
 const markOverlapTiles=markPartner?covered.filter(([x,y])=>s.towers.some(t=>t.type===markPartner&&dist(xy(t.cell),{x:x+.5,y:y+.5})<=stats(t,s).range)):null;
 const aura=type==='sun'?s.towers.filter(t=>t.type!=='sun'&&dist(origin,xy(t.cell))<=kind.auraRadius).map(t=>({cell:t.cell,already:!!auraSource(s,t)})):null;
 return {cell,origin,range,interval,damage,covered,...(['nova','bell','tide','phoenix'].includes(type)?{splash}:{}),cost:kind.cost,affordable:s.gold>=kind.cost,...(aura?{aura}: {}),...(wardAura?{wardAura,warderRadius:kind.warderRadius}:{}),...(pearlAura?{pearlAura,pearlRadius:kind.pearlRadius}:{}),...(heroAura?{heroAura}:{}),...(anchorAura?{anchorAura}:{}),...(markOverlapTiles?{markOverlapTiles,markPartner}:{}),...(gateTiles?{gateTiles}:{}),...(revealTiles?{revealTiles,newRevealTiles,revealRadius:kind.revealRadius}:{})};
}
function placementSuggestions(s,type){
 if(s.phase!=='build'||!Object.hasOwn(TOWERS,type))return [];
 const coveredCells=new Set(routeCoverage(s).filter(tile=>tile.count>0).map(tile=>tile.cell));
 const choices=[];
 for(let cell=0;cell<COLS*ROWS;cell++){
  const plan=deploymentPlan(s,type,cell);
  if(!plan||(!plan.covered.length&&!plan.aura?.length&&!plan.wardAura?.length&&!plan.pearlAura?.length&&!plan.heroAura?.inRange&&!plan.anchorAura?.inRange))continue;
  const newTiles=plan.covered.filter(([x,y])=>!coveredCells.has(y*COLS+x)).length;
  const furthest=s.path.indexOf(plan.covered[plan.covered.length-1]);
  choices.push({cell,newTiles,total:plan.covered.length,furthest,...(plan.aura?{supported:plan.aura.length,newSupport:plan.aura.filter(t=>!t.already).length}:{}),...(plan.wardAura?{warded:plan.wardAura.length,newWard:plan.wardAura.filter(t=>!t.already).length}:{}),...(plan.pearlAura?{pearled:plan.pearlAura.length,newPearl:plan.pearlAura.filter(t=>!t.already).length}:{}),...(plan.heroAura?{newHero:Number(plan.heroAura.inRange&&!plan.heroAura.already),heroInRange:plan.heroAura.inRange}: {}),...(plan.anchorAura?{newAnchor:Number(plan.anchorAura.inRange&&!plan.anchorAura.already),anchorInRange:plan.anchorAura.inRange}:{}),...(plan.markOverlapTiles?{markOverlap:plan.markOverlapTiles.length}:{}),...(plan.gateTiles?{gateTiles:plan.gateTiles.length}:{}),...(plan.revealTiles?{revealTiles:plan.revealTiles.length,newReveal:plan.newRevealTiles.length}:{})});
 }
 return choices.sort((a,b)=>(type==='sun'?(b.newSupport-a.newSupport||b.supported-a.supported):type==='warder'?(b.newWard-a.newWard||b.warded-a.warded):type==='pearl'?(b.newPearl-a.newPearl||b.pearled-a.pearled):type==='weaver'?((b.newHero||0)-(a.newHero||0)):type==='tidelantern'?((b.newAnchor||0)-(a.newAnchor||0)):type==='gate'?(b.gateTiles-a.gateTiles):type==='beacon'?(b.newReveal-a.newReveal||b.revealTiles-a.revealTiles):['opalspear','etcher'].includes(type)?b.markOverlap-a.markOverlap:0)||b.newTiles-a.newTiles||b.total-a.total||b.furthest-a.furthest||a.cell-b.cell).slice(0,3);
}
const guardianLimit=s=>s.mode==='practice'?PRACTICE_SCENARIOS[s.scenario]?.guardianLimit??null:null;
function place(s,type,cell){
 if(!['build','wave'].includes(s.phase))return 'Battle is over.';
 if(!TOWERS[type]||!validCell(cell)||s.pathSet.has(cell))return 'Choose an empty build tile, off the enemy path.';
 if(towerAt(s,cell))return 'That tile already has a tower.';
 const limit=guardianLimit(s);
 if(limit!==null&&s.towers.length>=limit)return 'Guardian limit reached. Sell one before deploying another.';
 if(s.gold<TOWERS[type].cost)return 'Not enough battle gold.';
 s.gold-=TOWERS[type].cost;s.towers.push({id:s.nextId++,type,cell,level:1,cooldown:0,spent:TOWERS[type].cost,spec:null,target:type==='hunter'?'support':type==='oath'?'boss':type==='opalspear'?'etched':'first'});return '';
}
function upgrade(s,cell){if(!['build','wave'].includes(s.phase))return 'Battle is over.';const t=towerAt(s,cell);if(!t)return 'Select a tower.';if(t.level>=maxLevel(t))return t.spec?'Max level reached.':'Max level reached. Choose an ascension path.';const cost=upgradeCost(t);if(s.gold<cost)return 'Not enough battle gold.';s.gold-=cost;t.spent+=cost;t.level++;return '';}
function specialize(s,cell,spec){if(!['build','wave'].includes(s.phase))return 'Battle is over.';const t=towerAt(s,cell);if(!t||t.level!==3||t.spec||!['focus','spread'].includes(spec))return 'Ascension unavailable.';t.spec=spec;return '';}
const SUPPORT_FOES=Object.freeze(['healer','warden','binder','courier','leech','nullscribe','glassmender','purifier','briar','undertow','siren','devourer']);
const supportEnemy=type=>SUPPORT_FOES.includes(type);
const TARGET_MODES=Object.freeze(['first','strong','near','weak','healer','warden','binder','boss','shielded','nullscribe','chilled','burning','repairable','linked','twilight','support','crown','etched']);
const targetAllowed=(type,mode)=>TARGET_MODES.includes(mode)&&(mode!=='chilled'||type==='glacier')&&(mode!=='burning'||type==='cinderblade')&&(mode!=='repairable'||type==='obsidian')&&(mode!=='linked'||['prism','rift'].includes(type))&&(mode!=='twilight'||type==='twilight')&&(mode!=='crown'||['hunter','exorcist'].includes(type))&&(mode!=='etched'||type==='opalspear');
function validateFormationBlueprint(raw){
 if(!raw||raw.version!==1||!Number.isInteger(raw.map)||!MAPS[raw.map]||!Array.isArray(raw.units)||!raw.units.length||raw.units.length>COLS*ROWS)return null;
 const board=create(raw.map),seen=new Set(),units=[];
 for(const unit of raw.units){
  if(!unit||!Object.hasOwn(TOWERS,unit.type)||!validCell(unit.cell)||board.pathSet.has(unit.cell)||seen.has(unit.cell)||!targetAllowed(unit.type,unit.target))return null;
  seen.add(unit.cell);units.push({type:unit.type,cell:unit.cell,target:unit.target});
 }
 units.sort((a,b)=>a.cell-b.cell);
 return {version:1,map:raw.map,units,cost:units.reduce((n,t)=>n+TOWERS[t.type].cost,0)};
}
function formationBlueprint(s){
 if(!s||s.mode!=='campaign'||s.phase!=='build'||!s.towers.length)return null;
 return validateFormationBlueprint({version:1,map:s.map,units:s.towers.map(t=>({type:t.type,cell:t.cell,target:t.target||'first'}))});
}
function applyFormationBlueprint(s,raw){
 if(!s||s.mode!=='campaign'||s.phase!=='build'||s.wave!==0)return 'Use a new campaign formation before wave 1.';
 if(s.towers.length)return 'This formation is not empty. No guardians changed.';
 const p=validateFormationBlueprint(raw);
 if(!p||p.map!==s.map)return 'Blueprint does not match this realm.';
 if(s.gold<p.cost)return 'Not enough gold to deploy this blueprint.';
 const towers=p.units.map((u,i)=>({id:s.nextId+i,type:u.type,cell:u.cell,level:1,cooldown:0,spent:TOWERS[u.type].cost,spec:null,target:u.target}));
 s.towers.push(...towers);s.gold-=p.cost;s.nextId+=towers.length;return '';
}
function setTarget(s,cell,mode){const t=towerAt(s,cell);if(!t||!targetAllowed(t.type,mode)||!['build','wave'].includes(s.phase))return false;t.target=mode;return true;}
function sell(s,cell){if(!['build','wave'].includes(s.phase))return 'Battle is over.';const t=towerAt(s,cell);if(!t)return 'Select a tower.';s.gold+=Math.floor(t.spent*.6);s.towers=s.towers.filter(x=>x!==t);if(s.practiceStats)s.practiceStats.sales++;return '';}
const PRACTICE_SCENARIOS={
 mixed:{name:'Mixed Patrol',hero:'akira',map:0,gold:500,tip:'Try targeting, slows and hero combos.',waves:[
  ['scout','swift','scout','scout','swift','scout'],
  ['armor','scout','shield','armor','healer','swift','shield'],
  ['scout','shield','armor','healer','swift','boss']
 ]},
 rush:{name:'Speed Drill',hero:'yuki',map:2,gold:650,tip:'Slow the rush through Crimson Shrine’s current.',waves:[
  ['swift','scout','swift','swift','phantom','swift'],
  ['swift','wraith','swift','phantom','swift','wraith','swift'],
  ['swift','phantom','swift','healer','swift','boss']
 ]},
 shields:{name:'Shield Drill',hero:'ren',map:5,gold:850,tip:'Test piercing and the Wardbreaker Seals.',waves:[
  ['shield','armor','shield','armor','shield'],
  ['armor','shield','titan','healer','shield','armor'],
  ['shield','titan','shield','healer','boss']
 ]},
 lanterns:{name:'Three Lanterns',hero:'akira',map:1,gold:720,guardianLimit:3,
  tip:'Field at most three guardians. Upgrade them or sell one to redeploy.',waves:[
  ['scout','swift','scout','scout','armor','swift'],
  ['scout','armor','healer','swift','shield','armor'],
  ['shield','healer','swift','armor','boss']
 ]},
 forest:{name:'Emberwood Purge',hero:'akira',map:4,gold:1000,
  tip:'Use burns to stop the forest’s regeneration. Prioritize Shamans to break the healing chain.',waves:[
  ['scout','armor','healer','swift','armor','healer'],
  ['healer','shield','titan','healer','swift','healer','armor'],
  ['healer','wraith','titan','healer','shield','boss']
 ]},
 mirrors:{name:'Mirror Court',hero:'akira',map:9,gold:1300,
  tip:'Silence the Warden with Prism Scribe, seal the Husk with fire, and keep both Crown Reflections away from the shrine.',waves:[
  ['scout','warden','scout','swift','armor','scout'],
  ['shield','husk','swift','warden','husk','healer'],
  ['husk','warden','shield','swift','empress']
 ]},
 galeRun:{name:'Gale Run',hero:'yuki',map:6,gold:1150,
  tip:'Deploy Gale Fan near the entry and ice farther along the route. Push at least three different Ash Hounds before they sprint.',waves:[
  ['hound','scout','hound','swift','hound','armor'],
  ['hound','swift','armor','hound','shield','hound','healer'],
  ['hound','shield','hound','titan','hound','boss']
 ]},
 tempestTrial:{name:'Storm Throne',hero:'yuki',map:10,gold:1550,
  tip:'Slow or freeze the Tempest King during a charge or dash. Gale Fan controls his escort.',waves:[
  ['hound','swift','hound','armor','scout'],
  ['hound','shield','armor','hound','healer','titan'],
  ['hound','shield','hound','tempest']
 ]},
 jadeBastion:{name:'Jade Bastion',hero:'ren',map:8,gold:1500,
  tip:'Build Sun Herald between rapid guardians and Prism Scribe. Keep the Scarabs under pressure so their shields cannot recover.',waves:[
  ['scarab','scout','scarab','swift','scarab','armor'],
  ['scarab','shield','healer','scarab','armor','scarab'],
  ['scarab','titan','scarab','healer','scarab','boss']
 ]},
 sovereignTrial:{name:'Sovereign Court',hero:'ren',map:8,gold:1700,
  tip:'Keep the Jade Sovereign under fire during its two healing rituals. Save Ren’s Stormfall for the ritual and boost allies with Sun Herald.',waves:[
  ['scarab','swift','scarab','armor','scout'],
  ['scarab','shield','healer','scarab','titan'],
  ['scarab','armor','scarab','sovereign']
 ]},
 moonlitSiege:{name:'Moonlit Siege',hero:'akira',map:9,gold:1650,
  tip:'Burn or freeze Binders to suppress the aura. Keep Moon Lance on durable enemies to land its charged third shots.',waves:[
  ['binder','scarab','scout','binder','armor','swift'],
  ['binder','titan','scarab','binder','shield','healer'],
  ['binder','scarab','titan','binder','boss']
 ]},
 mistHarbor:{name:'Mist Harbor',hero:'yuki',map:6,gold:1650,
  tip:'Group Tide Keeper and Frost Mage near bends. Defeat the Couriers while they are slowed or frozen to prevent haste pulses.',waves:[
  ['courier','scout','courier','swift','armor','swift'],
  ['courier','shield','courier','healer','scarab','swift'],
  ['courier','titan','courier','swift','boss']
 ]},
 mistTrial:{name:'Mist Court',hero:'yuki',map:11,gold:1800,
  tip:'Slow or freeze the Mist Regent during its two veils. Tide Keeper and Frost Mage cover the escort.',waves:[
  ['courier','swift','courier','armor','scout'],
  ['courier','shield','healer','courier','titan'],
  ['courier','armor','shield','regent','swift']
 ]},
 cinderForge:{name:'Cinder Forge',hero:'akira',map:7,gold:1750,
  tip:'Use Prism Scribe to expose Cinder Carapace. Ignite the core with Phoenix Brazier and Ember Witch, especially along the Ember Rifts.',waves:[
  ['cinder','scout','cinder','swift','armor','swift'],
  ['cinder','shield','cinder','healer','husk','swift'],
  ['cinder','titan','cinder','armor','boss']
 ]},
 opalVanguard:{name:'Opal Vanguard',hero:'aiko',map:0,gold:2200,
  tip:'Pair Moon Etcher with Opal Spear and use Etched priority. Hit six different marked foes with Opal Spear, then cast Aiko’s skill before the mark expires. Use Seal Monk against Devourers and Null Scribes.',waves:[
  ['opal','devourer','shield','opal','armor'],['nullscribe','opal','devourer','ram','titan'],['opal','nullscribe','devourer','opal','shield','titan']
 ]},
 opalEtching:{name:'Opal Etching',hero:'aiko',map:0,gold:1950,
  tip:'Deploy Moon Etcher and cast Beacon Weave on foes carrying the Moon Etcher mark. Remove at least two Opal Wards using the Etcher and land four marked skill hits.',waves:[
  ['opal','shield','opal','armor','swift'],['opal','ram','opal','titan','siren'],['opal','shield','opal','titan','armor']
 ]},
 beaconNetwork:{name:'Beacon Network',hero:'aiko',map:0,gold:1900,
  tip:'Cast Beacon Weave where enemies and guardians overlap. Place guardians just outside their normal range and land four actual hits that only the extended range makes possible.',waves:[
  ['shield','armor','titan','scout','swift'],['ram','shield','armor','titan','siren'],['ram','titan','shield','armor','siren']
 ]},
 oathWatch:{name:'Oath Watch',hero:'ren',map:0,gold:2500,
  tip:'Place Oathbreaker Knights near long bends and choose Boss priority. Land at least four direct bonus hits while bosses are actually charging; still use their real counters.',waves:[
  ['shield','solar','armor','swift','ram'],['siren','leviathan','shield','titan','undertow'],['armor','reefking','siren','ram','shield']
 ]},
 coralChoir:{name:'Coral Choir',hero:'mira',map:0,gold:1850,
  tip:'Deploy Pearl Sentinel near other guardians to preserve their range while Coral Sirens sing. Protect at least one guardian from an active song for a total of six seconds across all three waves.',waves:[
  ['siren','scout','shield','siren','swift'],['siren','armor','undertow','siren','hound'],['siren','ram','shield','siren','titan']
 ]},
 riptideRun:{name:'Riptide Run',hero:'mira',map:0,gold:1850,
  tip:'Move Mira as enemies arrive, then use Riptide Step on a living foe while movement is cooling down. Reposition immediately. Keep Star Weaver near Mira to recover her skill faster. Refresh two movement cooldowns and clear all three waves.',waves:[
  ['scout','shield','swift','armor','scout'],['undertow','shield','hound','armor','titan'],['ram','undertow','shield','titan','armor']
 ]},
 undertowRelay:{name:'Undertow Relay',hero:'sora',map:0,gold:1850,
  tip:'Place Tide Lantern near the path, and move Sora within its protection while Undertow Eels are close. Recover at least six seconds of movement cooldown under protected Undertow in three waves.',waves:[
  ['undertow','scout','shield','undertow','swift'],['undertow','armor','thorncharger','undertow','hound'],['undertow','ram','shield','undertow','titan']
 ]},
 thornRun:{name:'Thorn Run',hero:'yuki',map:0,gold:1800,
  tip:'Deploy Thorn Netter and Frost Mage near the bends. Break the Chargers’ shields while slowed or stop their active dash. Defeat all three waves and prevent four separate sprints.',waves:[
  ['thorncharger','scout','shield','thorncharger','swift'],['thorncharger','armor','scarab','thorncharger','hound'],['thorncharger','ram','shield','thorncharger','titan']
 ]},
 briarGrove:{name:'Briar Grove',hero:'yuki',map:0,gold:1750,
  tip:'Silence Briar Heralds with Seal Monk or freeze them with Yuki before their defeat. Use Verdant Hunters against support foes and Prism Scribe if shields are granted.',waves:[
  ['scout','briar','armor','purifier','briar','swift'],['shield','briar','healer','purifier','briar','titan'],['briar','armor','purifier','briar','shield','titan']
 ]},
 lotusRelay:{name:'Lotus Relay',hero:'hana',map:0,gold:1600,
  tip:'Group guardians near a bend. Use Lotus Pulse on enemies inside your formation to halve attack cooldowns of four different guardians.',waves:[
  ['shield','armor','titan','scarab','shield'],['ram','titan','scarab','anchor','shield'],['titan','ram','glassmender','titan','anchor']
 ]},
 moonwatch:{name:'Moonwatch',hero:'yuki',map:0,gold:1550,
  tip:'Deploy Moon Beacon beside the path. Reveal four distinct Phase Stalkers when they enter their one-time veil, then let other guardians finish them.',waves:[
  ['stalker','scout','stalker','armor','swift'],['stalker','shield','stalker','scarab','armor'],['stalker','ram','stalker','shield','titan']
 ]},
 twilightForge:{name:'Twilight Forge',hero:'yuki',map:0,gold:1700,
  tip:'Pair Ember Witch and Frost Mage then aim Twilight Archer at Dual status targets. Land bonus hits on six different enemies.',waves:[
  ['armor','shield','scarab','titan','shield'],['rime','shield','scarab','armor','ram'],['anchor','titan','ram','scarab','ram']
 ]},
 oracleTrial:{name:'Oracle Court',hero:'ren',map:0,gold:3400,
  tip:'During Threefold Rite, strike with one damage, one control and one support guardian. The preset Spirit Archer, Frost Mage and Moon Etcher count as distinct roles. Choose Boss priority and interrupt both rites.',waves:[
  ['opal','devourer','shield','armor','swift'],['opal','ram','nullscribe','titan','devourer'],['opal','armor','prismoracle','shield','ram','devourer']
 ]},
 sphinxTrial:{name:'Opal Court',hero:'aiko',map:0,gold:3100,
  tip:'Moon Etcher marks targets and Star Weaver helps recover the hero skill. Keep Beacon Weave ready, then hit the Sphinx while marked during Opal Riddle.',waves:[
  ['opal','shield','opal','armor','swift'],['opal','ram','siren','undertow','titan'],['opal','armor','sphinx','shield','ram','opal']
 ]},
 reefTrial:{name:'Pearl Court',hero:'mira',map:0,gold:2900,
  tip:'Pearl Sentinel protects two direct attackers. During Pearl Chorus, make two different protected guardians hit the Reef King before the charge ends.',waves:[
  ['siren','shield','hound','siren','armor'],['ram','siren','glassmender','undertow','titan'],['siren','armor','reefking','ram','purifier','shield']
 ]},
 abyssTrial:{name:'Abyssal Court',hero:'sora',map:6,gold:3100,
  tip:'Tidal Grasp: move Sora outside 2.6 tiles for 0.8 seconds during the four-second charge. Spirit Archer, Frost Mage and Star Weaver are ready.',waves:[
  ['thorncharger','shield','hound','thorncharger','glassmender'],['ram','thorncharger','scarab','shield','titan'],['thorncharger','armor','leviathan','ram','purifier','shield']
 ]},
 briarTrial:{name:'Briar Crown Court',hero:'yuki',map:20,gold:2850,
  tip:'Freeze or silence the linked Herald during the Queen’s crown. Verdant Hunter, Seal Monk and Frost Mage are ready. Win and interrupt at least one crown.',waves:[
  ['briar','scout','purifier','armor','shield'],['briar','titan','purifier','briar','ram'],['briar','briarqueen','purifier','shield','titan','glassmender']
 ]},
 lunarTrial:{name:'Lunarglass Court',hero:'ren',map:19,gold:2700,
  tip:'Keep Ren within 2.4 tiles of the charging Gatekeeper while a Moon Beacon covers it. Beacon, Frost Mage and Spirit Archer start ready.',waves:[
  ['stalker','scout','stalker','shield','armor'],['stalker','ram','glassmender','stalker','titan'],['shield','lunar','stalker','ram','titan','glassmender']
 ]},
 solarTrial:{name:'Solar Court',hero:'yuki',map:18,gold:2600,
  tip:'Burn and slow or freeze the Solar Colossus together. Ember Witch, Frost Mage and Tide Keeper start ready.',waves:[
  ['ram','scout','glassmender','swift','armor'],['ram','scarab','glassmender','anchor','shield'],['shield','solar','ram','glassmender','titan','swift']
 ]},
 lastStand:{name:'Last Stand',hero:'yuki',map:0,gold:1800,
  tip:'Deploy Gate Sentinels at the exit. Land boosted hits on four distinct Bastion Rams. Break their shields with Prism Scribe or Rift Hammer before they reach the shrine.',waves:[
  ['ram','scout','ram','swift','armor'],['ram','shield','ram','scarab','swift'],['ram','glassmender','ram','shield','anchor']
 ]},
 prismforgeTrial:{name:'Prismforge Court',hero:'ren',map:17,gold:2600,
  tip:'Set Prism Scribe or Rift Hammer to Linked priority to automatically switch between the linked escorts and Harbinger. Prism Scribe, Obsidian Needle and Rift Hammer start ready.',waves:[
  ['glassmender','shield','scarab','anchor','armor'],
  ['glassmender','titan','shield','anchor','scarab'],
  ['titan','glassharbinger','titan','glassmender','titan','anchor','shield','titan']
 ]},
 glassworks:{name:'Glassworks',hero:'sora',map:16,gold:2250,
  tip:'Mark shield-bearing foes using Obsidian Needle. Prevent four Glass Mender repairs on different marked enemies. Repairable priority spreads marks.',waves:[
  ['glassmender','shield','scarab','glassmender','anchor','armor'],
  ['glassmender','titan','shield','glassmender','scarab','anchor'],
  ['glassmender','shield','scarab','glassmender','anchor','rimedragon']
 ]},
 emberglassTrial:{name:'Emberglass Court',hero:'akira',map:16,gold:2500,
  tip:'Burn the Rime Dragon to interrupt its breath. Ember Witch, Cinder Duelist and Phoenix Brazier already guard the entrance.',waves:[
  ['rime','rime','scout','swift','armor'],
  ['rime','shield','rime','healer','titan'],
  ['rime','armor','rimedragon','rime','shield']
 ]},
 rimeForge:{name:'Rime Forge',hero:'yuki',map:15,gold:2200,
  tip:'Ignite the Rime Shells with Ember Witch or Phoenix Brazier. Cinder Duelist should land a boosted hit on six different burning Rime Shells.',waves:[
  ['rime','rime','scout','swift','armor'],
  ['rime','rime','shield','healer','titan'],
  ['rime','rime','armor','swift','boss']
 ]},
 chillFormation:{name:'Chilled Formation',hero:'yuki',map:15,gold:2050,
  tip:'Use Frost Mage or Yuki to chill the Lattice Sentinels. Glacier Ronin must land boosted hits on six different Lattice foes before victory.',waves:[
  ['lattice','lattice','scout','swift','armor'],
  ['lattice','lattice','shield','healer','titan'],
  ['lattice','lattice','armor','swift','boss']
 ]},
 frostspireTrial:{name:'Frostspire Court',hero:'yuki',map:15,gold:2350,
  tip:'Break the Monarch’s crystal shield using Rift Hammer and Prism Scribe. Freeze the Lattice escort and let Glacier Ronin exploit slowed or frozen foes.',waves:[
  ['lattice','lattice','swift','armor','scout'],
  ['lattice','shield','anchor','healer','titan'],
  ['lattice','shield','monarch','lattice','armor']
 ]},
 archiveTrial:{name:'Archive Court',hero:'ren',map:14,gold:2200,
  tip:'Place Ren within normal attack range of The Archivist during its seal. Scriptorium Sigils and Runic Quill strengthen basic hits; skills do not count toward interruption.',waves:[
  ['ink','scout','ink','swift','armor'],
  ['ink','shield','hourglass','healer','titan'],
  ['ink','anchor','shield','archivist','ink']
 ]},
 clockworkTrial:{name:'Clockwork Court',hero:'sora',map:13,gold:2100,
  tip:'Use Harmony Harp and three different attacking guardians to interrupt the Chronarch. Gear Relay gains damage when Sora is nearby.',waves:[
  ['cog','scout','anchor','swift','armor'],
  ['cog','shield','leech','anchor','titan'],
  ['cog','anchor','shield','chronarch','cog']
 ]},
 astralTrial:{name:'Astral Court',hero:'yuki',map:12,gold:1850,
  tip:'Move Yuki near the Astral Matriarch while she prepares her constellation. Keep Tide Keeper and Spirit Archer near the route for the moths.',waves:[
  ['moth','scout','moth','swift','armor'],
  ['moth','shield','cinder','moth','healer','titan'],
  ['moth','armor','shield','matriarch','moth']
 ]},
 runeWatch:{name:'Rune Watch',hero:'yuki',map:12,gold:1850,
  tip:'Place Star Weaver near Yuki. Use Frozen Realm to disable Rune Leeches; recover the hero skill while supported and not drained.',waves:[
  ['leech','scout','leech','swift','moth','armor'],
  ['leech','shield','leech','healer','scarab','swift'],
  ['leech','titan','leech','moth','boss']
 ]},
 anchorBreak:{name:'Anchor Break',hero:'sora',map:0,gold:1800,
  tip:'Place Rift Hammers at the entrance to break Anchor Sentinel shields and knock them back. Use other guardians farther along the route.',waves:[
  ['anchor','scout','anchor','swift','armor'],
  ['anchor','shield','anchor','healer','titan'],
  ['anchor','swift','anchor','armor','boss']
 ]},
 silentArchive:{name:'Silent Archive',hero:'yuki',map:14,gold:1950,
  tip:'The Null Scribes cleanse damage marks unless frozen. Freeze two at once with Frozen Realm, then let Rune Quill and Harmony Harp hit the other enemies.',waves:[
  ['nullscribe','nullscribe','ink','scout','armor'],
  ['nullscribe','nullscribe','hourglass','shield','healer'],
  ['nullscribe','nullscribe','ink','armor','boss']
 ]},
 hourglassRun:{name:'Hourglass Run',hero:'yuki',map:13,gold:1800,
  tip:'Allow Hourglass Sprites to reach the wind-up. Slow or freeze them at the four-second trigger, or during the dash. Frost Mage and Lotus Bell help at bends.',waves:[
  ['hourglass','hourglass','scout','armor','swift'],
  ['hourglass','hourglass','anchor','shield','healer'],
  ['hourglass','hourglass','cog','armor','boss']
 ]},
 windGate:{name:'Wind Gate',hero:'sora',map:6,gold:1700,
  tip:'Use Gale Break on pairs of Ash Hounds before their sprint. Frost Mage controls the survivors; wait for push resistance to expire before using Gale Fan.',waves:[
  ['hound','hound','scout','swift','armor'],
  ['hound','hound','shield','healer','titan'],
  ['hound','hound','swift','armor','boss']
 ]}
};
const ANCHOR_TARGET=PRACTICE_SCENARIOS.anchorBreak.waves.flat().filter(type=>type==='anchor').length;
const SCRIBE_TARGET=PRACTICE_SCENARIOS.silentArchive.waves.flat().filter(type=>type==='nullscribe').length;
const HOURGLASS_TARGET=PRACTICE_SCENARIOS.hourglassRun.waves.flat().filter(type=>type==='hourglass').length;
const WIND_HOUND_TARGET=PRACTICE_SCENARIOS.windGate.waves.flat().filter(type=>type==='hound').length;
const LEECH_TARGET=PRACTICE_SCENARIOS.runeWatch.waves.flat().filter(type=>type==='leech').length;
const CINDER_TARGET=PRACTICE_SCENARIOS.cinderForge.waves.flat().filter(type=>type==='cinder').length;
const COURIER_TARGET=PRACTICE_SCENARIOS.mistHarbor.waves.flat().filter(type=>type==='courier').length;
const BINDER_TARGET=PRACTICE_SCENARIOS.moonlitSiege.waves.flat().filter(type=>type==='binder').length;
const SCARAB_TARGET=PRACTICE_SCENARIOS.jadeBastion.waves.flat().filter(type=>type==='scarab').length;
const SHAMAN_TARGET=PRACTICE_SCENARIOS.forest.waves.flat().filter(type=>type==='healer').length;
const SENTINEL_TARGET=PRACTICE_SCENARIOS.shields.waves.flat().filter(type=>type==='shield').length;
const PRACTICE_GOALS=Object.freeze({
 mixed:'Win with at least 80% shrine health.',
 rush:'Win without letting an enemy through in wave 1.',
 shields:'Win and defeat all '+SENTINEL_TARGET+' Sentinels.',
 lanterns:'Win without selling a guardian.',
 forest:'Win and defeat all '+SHAMAN_TARGET+' Shamans.',
 mirrors:'Win, defeat the Mirror Empress and stop her reflections.',
 galeRun:'Win and push back three different Ash Hounds.',
 tempestTrial:'Win, defeat the Tempest King and stop at least one storm rush.',
 anchorBreak:'Win, defeat all '+ANCHOR_TARGET+' Anchor Sentinels and knock back three different Anchors by breaking their shield with Rift Hammer.',
 silentArchive:'Win, defeat all '+SCRIBE_TARGET+' Null Scribes and freeze four different Scribes with Yuki’s Frozen Realm.',
 hourglassRun:'Win, defeat all '+HOURGLASS_TARGET+' Hourglass Sprites and cancel four actual dashes on different Sprites by slowing or freezing.',
 windGate:'Win, defeat all '+WIND_HOUND_TARGET+' Ash Hounds and push three different Hounds with Sora’s Gale Break.',
 runeWatch:'Win, defeat all '+LEECH_TARGET+' Rune Leeches and recover your skill for five seconds with Star Weaver support while not drained.',
 opalVanguard:'Win and land Opal Spear bonus hits on six distinct Moon Etcher-marked foes.',
 opalEtching:'Win, remove two Opal Wards with Moon Etcher and hit four marked foes with hero skills.',
 beaconNetwork:'Win and land four direct guardian hits beyond their ordinary range while Beacon Weave is active.',
 oathWatch:'Win and land four actual Oathbreaker bonus hits on charging bosses.',
 coralChoir:'Win and maintain at least six seconds of active Pearl protection against Coral Sirens.',
 riptideRun:'Win and refresh two actual movement cooldowns using Mira’s Riptide Step.',
 undertowRelay:'Win and recover at least six seconds of movement cooldown while protected from an active Undertow Eel.',
 thornRun:'Win and prevent or stop four separate Thorn Charger sprints with slow or freeze.',
 briarGrove:'Win and defeat four Briar Heralds while frozen or silenced, preventing their shield gifts.',
 lotusRelay:'Win and accelerate attack cooldowns of four distinct guardians using Hana’s Lotus Pulse.',
 moonwatch:'Win and reveal four distinct Phase Stalkers with Moon Beacon.',
 twilightForge:'Win and land Twilight Archer bonus hits on six distinct enemies with both burning and chilled status.',
 oracleTrial:'Win, defeat the Prism Oracle and interrupt both Threefold Rites using all three guardian roles.',
 sphinxTrial:'Win, defeat the Opal Sphinx and interrupt its Opal Riddle with a marked hero skill.',
 reefTrial:'Win, defeat the Reef King and interrupt at least one Pearl Chorus.',
 abyssTrial:'Win, defeat the Abyssal Leviathan and evade at least one Tidal Grasp by retreating the hero.',
 briarTrial:'Win, defeat the Briar Queen and interrupt at least one crown by freezing or silencing the linked Herald.',
 lunarTrial:'Win, defeat Lunar Gatekeeper and interrupt at least one shroud with hero and Moon Beacon in range.',
 solarTrial:'Win, defeat Solar Colossus and interrupt at least one solar surge with simultaneous fire and frost.',
 lastStand:'Win and land boosted Gate Sentinel hits on four distinct Bastion Rams.',
 prismforgeTrial:'Win, defeat Glass Harbinger and interrupt a ritual that actually linked at least one escort.',
 glassworks:'Win and prevent Glass Mender shield repair on four distinct marked foes.',
 emberglassTrial:'Win, defeat the Rime Dragon and interrupt at least one Rime Breath with fire.',
 rimeForge:'Win and land boosted Cinder Duelist hits on six distinct burning Rime Shells.',
 chillFormation:'Win and land boosted Glacier Ronin hits on six distinct chilled Lattice Sentinels.',
 frostspireTrial:'Win, defeat the Frostspire Monarch and shatter at least one crystal ward.',
 archiveTrial:'Win, defeat The Archivist and interrupt at least one archive seal with two normal hero attacks.',
 clockworkTrial:'Win, defeat The Chronarch and interrupt at least one time lock with three different guardians.',
 astralTrial:'Win, defeat the Astral Matriarch and break at least one constellation by moving the hero nearby.',
 cinderForge:'Win, defeat all '+CINDER_TARGET+' Cinder Carapaces and burn at least four different exposed cores.',
 mistTrial:'Win, defeat the Mist Regent and disperse at least one shielding veil.',
 mistHarbor:'Win, defeat all '+COURIER_TARGET+' Mist Couriers and prevent the pulse of at least four by slowing or freezing them.',
 moonlitSiege:'Win, defeat all '+BINDER_TARGET+' Dusk Binders and land charged Moon Lance hits on three different enemies.',
 sovereignTrial:'Win, defeat the Jade Sovereign and interrupt at least one healing ritual.',
 jadeBastion:'Win, defeat all '+SCARAB_TARGET+' Jade Scarabs and hit three different Scarabs with Sun Herald-boosted direct attacks.'
});
function practiceObjective(s){
 if(s.mode!=='practice'||!s.practiceStats)return null;
 const {openingLeaks,sentinels,shamans,sales,empresses,reflectionLeaks}=s.practiceStats;
 let met,detail;
 switch(s.scenario){
  case 'rush':met=openingLeaks===0;detail=openingLeaks+' escaped in wave 1';break;
  case 'shields':met=sentinels>=SENTINEL_TARGET;detail=sentinels+'/'+SENTINEL_TARGET+' Sentinels defeated';break;
  case 'forest':met=shamans>=SHAMAN_TARGET;detail=shamans+'/'+SHAMAN_TARGET+' Shamans defeated';break;
  case 'mirrors':met=empresses>=1&&reflectionLeaks===0;detail=empresses+'/1 Empress defeated · '+reflectionLeaks+' reflections escaped';break;
  case 'tempestTrial':{const stopped=s.practiceStats.tempestGrounded||0,killed=s.practiceStats.tempestDefeated||0;met=stopped>=1&&killed>=1;detail=killed+'/1 Tempest King defeated · '+stopped+' rushes stopped';break;}
  case 'anchorBreak':{const killed=s.practiceStats.anchors||0,pushed=s.practiceStats.riftAnchors||0;met=killed>=ANCHOR_TARGET&&pushed>=3;detail=killed+'/'+ANCHOR_TARGET+' Anchors defeated · '+Math.min(pushed,3)+'/3 shield-break knockbacks';break;}
  case 'silentArchive':{const killed=s.practiceStats.nullScribes||0,frozen=s.practiceStats.frozenScribes||0;met=killed>=SCRIBE_TARGET&&frozen>=4;detail=killed+'/'+SCRIBE_TARGET+' Scribes defeated · '+Math.min(frozen,4)+'/4 frozen by Yuki';break;}
  case 'hourglassRun':{const killed=s.practiceStats.hourglasses||0,stopped=s.practiceStats.hourStopped||0;met=killed>=HOURGLASS_TARGET&&stopped>=4;detail=killed+'/'+HOURGLASS_TARGET+' Sprites defeated · '+Math.min(stopped,4)+'/4 dashes canceled';break;}
  case 'windGate':{const killed=s.practiceStats.windHounds||0,pushed=s.practiceStats.soraHounds||0;met=killed>=WIND_HOUND_TARGET&&pushed>=3;detail=killed+'/'+WIND_HOUND_TARGET+' Hounds defeated · '+Math.min(pushed,3)+'/3 pushed by Gale Break';break;}
  case 'runeWatch':{const killed=s.practiceStats.leeches||0,time=s.practiceStats.weaverTime||0;met=killed>=LEECH_TARGET&&time>=5;detail=killed+'/'+LEECH_TARGET+' Leeches defeated · '+Math.min(5,Math.floor(time))+'/5s supported recovery';break;}
  case 'opalVanguard':{const hits=s.practiceStats.opalspearHits||0;met=hits>=6;detail=Math.min(hits,6)+'/6 distinct marked foes hit';break;}
  case 'opalEtching':{const marks=s.practiceStats.etcherSkills||0,wards=s.practiceStats.opalEtched||0;met=marks>=4&&wards>=2;detail=Math.min(wards,2)+'/2 Opal Wards etched · '+Math.min(marks,4)+'/4 marked skill hits';break;}
  case 'beaconNetwork':{const hits=s.practiceStats.aikoExtendedHits||0;met=hits>=4;detail=Math.min(hits,4)+'/4 extended-range hits';break;}
  case 'oathWatch':{const hits=s.practiceStats.oathChargeHits||0;met=hits>=4;detail=Math.min(hits,4)+'/4 charging boss hits';break;}
  case 'coralChoir':{const time=s.practiceStats.pearlProtectedTime||0;met=time>=6-1e-8;detail=Math.min(time,6).toFixed(1)+'/6.0s protected attack range';break;}
  case 'riptideRun':{const count=s.practiceStats.miraRefreshes||0;met=count>=2;detail=Math.min(count,2)+'/2 movement cooldowns refreshed';break;}
  case 'undertowRelay':{const time=s.practiceStats.undertowProtectedTime||0;met=time>=6-1e-8;detail=Math.min(time,6).toFixed(1)+'/6.0s protected move recovery';break;}
  case 'thornRun':{const count=s.practiceStats.thornStopped||0;met=count>=4;detail=Math.min(count,4)+'/4 Charger sprints stopped';break;}
  case 'briarGrove':{const count=s.practiceStats.briarStopped||0;met=count>=4;detail=Math.min(count,4)+'/4 Herald gifts suppressed';break;}
  case 'lotusRelay':{const count=s.practiceStats.hanaAccelerated||0;met=count>=4;detail=Math.min(count,4)+'/4 guardian attacks accelerated';break;}
  case 'moonwatch':{const hits=s.practiceStats.stalkersRevealed||0;met=hits>=4;detail=Math.min(hits,4)+'/4 Phase Stalkers revealed';break;}
  case 'twilightForge':{const hit=s.practiceStats.twilightHits||0;met=hit>=6;detail=Math.min(hit,6)+'/6 dual-status foes hit';break;}
  case 'oracleTrial':{const killed=s.practiceStats.oracleDefeated||0,stopped=s.practiceStats.oracleRites||0;met=killed>=1&&stopped>=2;detail=killed+'/1 Prism Oracle defeated · '+Math.min(stopped,2)+'/2 rites interrupted';break;}
  case 'sphinxTrial':{const killed=s.practiceStats.sphinxDefeated||0,stopped=s.practiceStats.sphinxRiddles||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Opal Sphinx defeated · '+stopped+' '+(stopped===1?'riddle':'riddles')+' interrupted';break;}
  case 'reefTrial':{const killed=s.practiceStats.reefKingDefeated||0,stopped=s.practiceStats.reefChoruses||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Reef King defeated · '+stopped+' choruses interrupted';break;}
  case 'abyssTrial':{const killed=s.practiceStats.leviathanDefeated||0,stopped=s.practiceStats.abyssGraspsStopped||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Abyssal Leviathan defeated · '+stopped+' grasps evaded';break;}
  case 'briarTrial':{const killed=s.practiceStats.briarQueenDefeated||0,stopped=s.practiceStats.briarCrownStopped||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Briar Queen defeated · '+stopped+' crowns interrupted';break;}
  case 'lunarTrial':{const killed=s.practiceStats.lunarBosses||0,stopped=s.practiceStats.lunarShroudsStopped||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Gatekeeper defeated · '+stopped+' lunar shrouds interrupted';break;}
  case 'solarTrial':{const killed=s.practiceStats.solarBosses||0,stopped=s.practiceStats.solarSurgesStopped||0;met=killed>=1&&stopped>=1;detail=killed+'/1 Colossus defeated · '+stopped+' solar surges interrupted';break;}
  case 'lastStand':{const hit=s.practiceStats.gateRams||0;met=hit>=4;detail=Math.min(hit,4)+'/4 Bastion Rams hit in the final stretch';break;}
  case 'prismforgeTrial':{const killed=s.practiceStats.glassHarbingers||0,broken=s.practiceStats.glassRituals||0;met=killed>=1&&broken>=1;detail=killed+'/1 Harbinger defeated · '+broken+' linked rituals interrupted';break;}
  case 'glassworks':{const blocked=s.practiceStats.glassRepairsBlocked||0;met=blocked>=4;detail=Math.min(blocked,4)+'/4 distinct shield repairs prevented';break;}
  case 'emberglassTrial':{const killed=s.practiceStats.rimeDragons||0,broken=s.practiceStats.rimeBreathsBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Dragon defeated · '+broken+' rime breaths interrupted';break;}
  case 'rimeForge':{const hit=s.practiceStats.burningRime||0;met=hit>=6;detail=hit+'/6 burning Rime Shells hit';break;}
  case 'chillFormation':{const hit=s.practiceStats.chilledLattice||0;met=hit>=6;detail=hit+'/6 chilled Lattice Sentinels hit';break;}
  case 'frostspireTrial':{const killed=s.practiceStats.monarchs||0,broken=s.practiceStats.crystalWardsBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Monarch defeated · '+broken+' crystal wards shattered';break;}
  case 'archiveTrial':{const killed=s.practiceStats.archivists||0,broken=s.practiceStats.archiveSealsBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Archivist defeated · '+broken+' archive seals broken';break;}
  case 'clockworkTrial':{const killed=s.practiceStats.chronarchs||0,broken=s.practiceStats.timeLocksBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Chronarch defeated · '+broken+' time locks broken';break;}
  case 'astralTrial':{const killed=s.practiceStats.matriarchs||0,broken=s.practiceStats.constellationsBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Astral Matriarch defeated · '+broken+' constellations broken';break;}
  case 'cinderForge':{const killed=s.practiceStats.cinders||0,burned=s.practiceStats.cinderBurns||0;met=killed>=CINDER_TARGET&&burned>=4;detail=killed+'/'+CINDER_TARGET+' Carapaces defeated · '+Math.min(burned,4)+'/4 exposed cores burned';break;}
  case 'mistTrial':{const killed=s.practiceStats.regents||0,broken=s.practiceStats.veilsBroken||0;met=killed>=1&&broken>=1;detail=killed+'/1 Mist Regent defeated · '+broken+' veils dispersed';break;}
  case 'mistHarbor':{const killed=s.practiceStats.couriers||0,quiet=s.practiceStats.quietCouriers||0;met=killed>=COURIER_TARGET&&quiet>=4;detail=killed+'/'+COURIER_TARGET+' Couriers defeated · '+Math.min(quiet,4)+'/4 pulses prevented';break;}
  case 'moonlitSiege':{const killed=s.practiceStats.binders||0,strikes=s.practiceStats.moonStrikes||0;met=killed>=BINDER_TARGET&&strikes>=3;detail=killed+'/'+BINDER_TARGET+' Dusk Binders defeated · '+Math.min(strikes,3)+'/3 enemies hit by charged lances';break;}
  case 'sovereignTrial':{const broken=s.practiceStats.jadeRituals||0,killed=s.practiceStats.sovereigns||0;met=broken>=1&&killed>=1;detail=killed+'/1 Jade Sovereign defeated · '+broken+' rituals broken';break;}
  case 'jadeBastion':{const killed=s.practiceStats.scarabs||0,boosted=s.practiceStats.sunScarabs||0;met=killed>=SCARAB_TARGET&&boosted>=3;detail=killed+'/'+SCARAB_TARGET+' Jade Scarabs defeated · '+Math.min(boosted,3)+'/3 affected by boosted attacks';break;}
  case 'galeRun':{const count=s.practiceStats.houndsPushed||0;met=count>=3;detail=Math.min(count,3)+'/3 different Ash Hounds pushed';break;}
  case 'lanterns':met=sales===0;detail=sales+(sales===1?' guardian sold':' guardians sold');break;
  default:met=s.lives*5>=s.maxLives*4;detail=Math.floor(100*s.lives/s.maxLives)+'% shrine health';
 }
 return {label:PRACTICE_GOALS[s.scenario],detail,complete:s.phase==='won'&&met};
}
const practiceScenario=id=>Object.hasOwn(PRACTICE_SCENARIOS,id)?id:'mixed';
const nullScribesInMode=(map,mode,scenario)=>mode==='survival'||(mode==='campaign'&&(map===14||map===23||map===24))||(mode==='practice'&&PRACTICE_SCENARIOS[scenario]?.waves.some(w=>w.includes('nullscribe')));
const bindersInMode=(map,mode,scenario)=>mode==='survival'||(mode==='campaign'&&map>=9)||(mode==='practice'&&scenario==='moonlitSiege');
const wardensInMode=(map,mode,scenario)=>mode==='survival'||(mode==='campaign'&&map>=4)||(mode==='practice'&&scenario==='mirrors');
function createMirrorTrial(){
 const choice=PRACTICE_SCENARIOS.mirrors;
 const s=create(choice.map,{mode:'practice',scenario:'mirrors',difficulty:'normal',fixedKit:true});
 place(s,'prism',32);setTarget(s,32,'warden');place(s,'bell',31);
 s.quickTrial=true;
 s.notice='Prism Scribe and Lotus Bell are ready. Build support, then launch wave 1.';
 return s;
}
function createTempestTrial(){
 const s=create(10,{mode:'practice',scenario:'tempestTrial',difficulty:'normal',fixedKit:true});
 place(s,'frost',11);place(s,'gale',13);
 s.quickTrial=true;s.notice='Frost Mage and Gale Fan ready. Stop the Tempest King’s rushes!';
 return s;
}
function createSovereignTrial(){
 const s=create(8,{mode:'practice',scenario:'sovereignTrial',difficulty:'normal',fixedKit:true});
 place(s,'sun',43);place(s,'prism',33);s.quickTrial=true;
 s.notice='Sun Herald and Prism Scribe ready. Break the Jade Sovereign’s healing rituals!';
 return s;
}
function createMistTrial(){
 const s=create(11,{mode:'practice',scenario:'mistTrial',difficulty:'normal',fixedKit:true});
 place(s,'tide',40);place(s,'frost',52);s.quickTrial=true;
 s.notice='Tide Keeper and Frost Mage ready. Slow or freeze the Regent before its veil completes!';
 return s;
}
function createOracleTrial(){const s=create(0,{mode:'practice',scenario:'oracleTrial',difficulty:'normal',fixedKit:true});place(s,'spirit',11);place(s,'frost',12);place(s,'etcher',1);for(const tower of s.towers)setTarget(s,tower.cell,'boss');moveHero(s,21);s.quickTrial=true;s.notice='Spirit Archer, Frost Mage and Moon Etcher ready. Three roles interrupt Threefold Rite!';return s;}
function createSphinxTrial(){const s=create(0,{mode:'practice',scenario:'sphinxTrial',difficulty:'normal',fixedKit:true});place(s,'etcher',11);place(s,'weaver',12);place(s,'spirit',1);moveHero(s,21);s.quickTrial=true;s.notice='Moon Etcher, Star Weaver and Spirit Archer ready. Save a marked skill hit for Opal Riddle!';return s;}
function createReefTrial(){const s=create(0,{mode:'practice',scenario:'reefTrial',difficulty:'normal',fixedKit:true});place(s,'pearl',11);place(s,'spirit',12);place(s,'frost',1);moveHero(s,21);s.quickTrial=true;s.notice='Pearl Sentinel protects Spirit Archer and Frost Mage. Interrupt Pearl Chorus with two protected hits!';return s;}
function createAbyssTrial(){
 const s=create(6,{mode:'practice',scenario:'abyssTrial',difficulty:'normal',fixedKit:true});
 place(s,'spirit',24);place(s,'frost',33);place(s,'weaver',46);moveHero(s,32);
 s.quickTrial=true;s.notice='Spirit Archer, Frost Mage and Star Weaver ready. Retreat the hero during Tidal Grasp!';
 return s;
}
function createBriarTrial(){
 const s=create(20,{mode:'practice',scenario:'briarTrial',difficulty:'normal',fixedKit:true});
 place(s,'hunter',24);place(s,'exorcist',23);setTarget(s,23,'support');place(s,'frost',46);moveHero(s,22);
 s.quickTrial=true;s.notice='Verdant Hunter, Seal Monk and Frost Mage ready. Freeze or silence the linked Herald!';
 return s;
}
function createLunarTrial(){
 const s=create(19,{mode:'practice',scenario:'lunarTrial',difficulty:'normal',fixedKit:true});
 place(s,'beacon',12);place(s,'frost',22);place(s,'spirit',32);moveHero(s,21);
 s.quickTrial=true;s.notice='Moon Beacon, Frost Mage and Spirit Archer ready. Keep Ren close to the Gatekeeper.';
 return s;
}
function createSolarTrial(){
 const s=create(18,{mode:'practice',scenario:'solarTrial',difficulty:'normal',fixedKit:true});
 place(s,'flame',31);place(s,'frost',43);place(s,'tide',51);moveHero(s,42);
 s.quickTrial=true;s.notice='Ember Witch, Frost Mage and Tide Keeper ready. Burn and slow the Colossus together!';
 return s;
}
function createPrismforgeTrial(){
 const s=create(17,{mode:'practice',scenario:'prismforgeTrial',difficulty:'normal',fixedKit:true});
 place(s,'prism',11);place(s,'obsidian',12);place(s,'rift',24);setTarget(s,12,'repairable');moveHero(s,32);s.quickTrial=true;
 s.notice='Prism Scribe, Obsidian Needle and Rift Hammer ready. Break the Harbinger’s linked shields!';
 return s;
}
function createEmberglassTrial(){
 const s=create(16,{mode:'practice',scenario:'emberglassTrial',difficulty:'normal',fixedKit:true});
 place(s,'flame',32);place(s,'cinderblade',42);place(s,'phoenix',52);setTarget(s,42,'burning');moveHero(s,31);s.quickTrial=true;
 s.notice='Ember Witch, Cinder Duelist and Phoenix Brazier ready. Ignite the Rime Dragon to stop its breath!';
 return s;
}
function createFrostspireTrial(){
 const s=create(15,{mode:'practice',scenario:'frostspireTrial',difficulty:'normal',fixedKit:true});
 place(s,'rift',51);place(s,'prism',53);place(s,'glacier',33);moveHero(s,32);s.quickTrial=true;
 s.notice='Rift Hammer, Prism Scribe and Glacier Ronin ready. Shatter the Monarch’s crystal shield!';
 return s;
}
function createArchiveTrial(){
 const s=create(14,{mode:'practice',scenario:'archiveTrial',difficulty:'normal',fixedKit:true});
 place(s,'quill',23);place(s,'frost',31);place(s,'spirit',13);moveHero(s,22);s.quickTrial=true;
 s.notice='Runic Quill, Frost Mage and Spirit Archer ready. Interrupt the Archivist with normal hero attacks!';
 return s;
}
function createClockworkTrial(){
 const s=create(13,{mode:'practice',scenario:'clockworkTrial',difficulty:'normal',fixedKit:true});
 place(s,'harp',23);place(s,'frost',31);place(s,'rift',11);moveHero(s,22);s.quickTrial=true;
 s.notice='Harmony Harp, Frost Mage and Rift Hammer ready. Interrupt the Chronarch with three different guardians!';
 return s;
}
function createAstralTrial(){
 const s=create(12,{mode:'practice',scenario:'astralTrial',difficulty:'normal',fixedKit:true});
 place(s,'tide',23);place(s,'spirit',20);s.quickTrial=true;
 s.notice='Tide Keeper and Spirit Archer ready. Move the hero near the Matriarch to break constellations!';
 return s;
}
function waveQueue(w,map=0,mode='campaign',scenario='mixed'){if(mode==='practice')return PRACTICE_SCENARIOS[practiceScenario(scenario)].waves[w-1]?.slice()||[];if(mode==='survival'){const q=[];for(let i=0;i<Math.min(70,8+w*2);i++)q.push(w>=12&&i%9===0?'titan':w>=8&&i%7===0?'phantom':w>=5&&i%6===0?'healer':w>=4&&i%5===0?'armor':i%3===0?'swift':'scout');if(w>=9&&w%3===0)q[4]='warden';if(w>=11&&w%3===2)q[9]='husk';if(w>=13&&w%3===1)q[7]='hound';if(w>=15&&w%4===3)q[11]='scarab';if(w>=19&&w%4===1)q[12]='binder';if(w>=22&&w%4===2)q[15]='courier';if(w>=23&&w%4===3)q[16]='cinder';if(w>=26&&w%4===2)q[18]='moth';if(w>=27&&w%4===3)q[19]='leech';if(w>=29&&w%4===1)q[20]='anchor';if(w>=32&&w%4===0)q[21]='cog';if(w>=34&&w%4===2)q[22]='hourglass';if(w>=36&&w%4===0)q[23]='ink';if(w>=44&&w%4===0)q[24]='nullscribe';if(w>=45&&w%4===1)q[25]='lattice';if(w>=47&&w%4===3)q[26]='rime';if(w>=58&&w%4===2)q[28]='glassmender';if(w>=70&&w%4===2)q[30]='ram';if(w>=80&&w%4===0)q[31]='stalker';if(w>=90&&w%4===2)q[32]='purifier';if(w>=100&&w%4===0)q[33]='briar';if(w>=110&&w%4===2)q[34]='thorncharger';if(w>=120&&w%4===0)q[35]='undertow';if(w>=130&&w%4===2)q[36]='siren';if(w>=142&&w%4===2)q[37]='opal';if(w>=156&&w%4===0)q[38]='devourer';if(w%5===0)q.push('boss');else if(w>=53&&w%20===13)q.push('rimedragon');else if(w>=66&&w%20===6)q.push('glassharbinger');else if(w>=77&&w%20===17)q.push('solar');else if(w>=84&&w%20===4)q.push('lunar');else if(w>=107&&w%20===7)q.push('briarqueen');else if(w>=118&&w%20===18)q.push('leviathan');else if(w>=139&&w%20===19)q.push('reefking');else if(w>=151&&w%20===11)q.push('sphinx');else if(w>=163&&w%20===3)q.push('prismoracle');else if(w>=16&&w%10===6)q.push('empress');else if(w>=17&&w%10===7)q.push('sovereign');else if(w>=18&&w%10===8)q.push('tempest');else if(w>=19&&w%10===9)q.push('regent');else if(w>=31&&w%10===1)q.push('matriarch');else if(w>=32&&w%10===2)q.push('chronarch');else if(w>=43&&w%10===3)q.push('archivist');else if(w>=44&&w%10===4)q.push('monarch');return q;}const queue=[],total=MAPS[map]?.waves||10;for(let i=0;i<5+w*2;i++){queue.push(w>=7&&i%11===7?'wraith':w>=6&&i%9===6?'healer':w>=5&&i%8===4?'shield':w>=3&&i%7===5?'armor':w>=2&&i%4===2?'swift':'scout');}if(wardensInMode(map,mode)&&(w===7||w===10))queue[8]='warden';if(map>=5&&(w===8||w===11))queue[10]='husk';if(map>=6&&(w===6||w===9))queue[3]='hound';if(map===7&&(w===8||w===13))queue[11]='cinder';if(map===12&&(w===9||w===14))queue[13]='cinder';if(map===12&&(w===8||w===15||w===19))queue[14]='moth';if(map===12&&(w===9||w===18))queue[15]='leech';if(map===12&&(w===13||w===20))queue[16]='anchor';if(map===13&&(w===8||w===14||w===21))queue[14]='anchor';if(map===13&&(w===10||w===17))queue[15]='leech';if(map===13&&(w===6||w===15||w===22))queue[12]='cog';if(map===13&&(w===7||w===16||w===23))queue[13]='hourglass';if(map===14&&(w===8||w===17||w===23))queue[14]='cog';if(map===14&&(w===10||w===19||w===24))queue[15]='hourglass';if(map===14&&(w===11||w===18))queue[16]='leech';if(map===14&&(w===6||w===15||w===22))queue[13]='ink';if(map===14&&(w===9||w===16||w===25))queue[18]='nullscribe';if((map===14||map===15||map===16)&&(w===7||w===12||w===21))queue[9]='lattice';if(map===16&&(w===6||w===10||w===17||w===23||w===29))queue[12]='rime';if(map===16&&(w===10||w===23||w===29))queue[15]='rime';if(map===17&&(w===8||w===15||w===22||w===27||w===30)){queue[10]='glassmender';queue[11]='shield';queue[12]='scarab';}if(map===17&&(w===15||w===22||w===27||w===30))queue[16]='anchor';if(map===18&&[6,10,18,24,31,34].includes(w)){queue[10]='ram';queue[11]='glassmender';queue[12]='scarab';if(w>=18)queue[16]='ram';}if(map===19&&[7,11,16,23,30,36].includes(w)){queue[10]='stalker';queue[14]='stalker';if(w>=23)queue[18]='glassmender';}if(map===19&&[18,28,36].includes(w)){queue[16]='ram';queue[17]='glassmender';}if(map===20&&[6,11,17,24,31,38].includes(w)){queue[14]='briar';queue[16]='purifier';if(w>=17)queue[20]='briar';}if(map===20&&[12,22,30,38].includes(w)){queue[15]='glassmender';queue[19]='ram';}if(map===21&&[6,10,16,23,31,40].includes(w)){queue[12]='thorncharger';queue[15]='glassmender';if(w>=16)queue[20]='thorncharger';}if(map===21&&[12,24,32,40].includes(w)){queue[16]='briar';queue[19]='ram';}if(map===21&&[16,26,36].includes(w))queue[18]='undertow';if(map===21&&[18,28,38].includes(w))queue[19]='siren';if(map===22&&[6,12,18,28,34,42].includes(w)){queue[12]='siren';queue[15]='undertow';if(w>=18)queue[20]='siren';}if(map===22&&[16,26,36].includes(w))queue[19]='opal';if(map===23&&[6,14,22,30,38,44].includes(w)){queue[12]='opal';queue[15]='siren';if(w>=14)queue[20]='opal';}if(map===23&&[10,20,34,44].includes(w)){queue[14]='undertow';queue[18]='thorncharger';}if(map===23&&[14,30,38].includes(w))queue[24]='nullscribe';if(map===23&&[18,26,40].includes(w))queue[25]='devourer';if(map===24&&[8,16,24,34,44].includes(w)){queue[13]='devourer';queue[15]='opal';if(w>=16)queue[20]='nullscribe';}if(map===24&&[12,22,36,46].includes(w)){queue[17]='siren';queue[19]='ram';}if(map===22&&[10,20,30,42].includes(w)){queue[14]='glassmender';queue[18]='ram';}if(map>=8&&(w===7||w===12))queue[11]='scarab';if(map>=9&&(w===8||w===13))queue[12]='binder';if(map>=10&&(w===7||w===14))queue[10]='courier';if(w===5||w===8||w===12)queue.push('armor','shield');if(w===Math.ceil(total/2)&&total>10)queue.push(map===8?'sovereign':map===9?'empress':map===10?'tempest':map===11?'regent':map===12?'tempest':map===13?'sovereign':map===14?'tempest':map===15?'matriarch':map===16?'monarch':map===17?'rimedragon':map===18?'sovereign':map===23?'lunar':map>=19?'solar':'boss');if(map===12&&w===16)queue.push('regent');if(map===13&&w===18)queue.push('matriarch');if(map===14&&w===20)queue.push('chronarch');if(map===15&&w===20)queue.push('archivist');if(map===16&&w===22)queue.push('chronarch');if(map===17&&w===24)queue.push('monarch');if(map===18&&w===26)queue.push('rimedragon');if(map===19&&w===27)queue.push('glassharbinger');if(map===20&&w===30)queue.push('lunar');if(map===21&&w===32)queue.push('briarqueen');if(map===22&&w===32)queue.push('leviathan');if(map===23&&w===34)queue.push('reefking');if(map===24&&w===36)queue.push('sphinx');if(w===total)queue.push(map===12?'matriarch':map===13?'chronarch':map===14?'archivist':map===15?'monarch':map===16?'rimedragon':map===24?'prismoracle':map===23?'sphinx':map===22?'reefking':map===21?'leviathan':map===20?'briarqueen':map===19?'lunar':map>=17?'glassharbinger':'boss');return queue;}
function campaignBosses(map){
 if(!Number.isInteger(map)||!MAPS[map])return [];
 const encounters=[];
 for(let wave=1;wave<=MAPS[map].waves;wave++)for(const type of waveQueue(wave,map,'campaign'))if(isBoss(type))encounters.push({wave,type});
 return encounters;
}
function wavePreview(s){const count={};for(const type of waveQueue(Math.min(s.totalWaves,s.wave+1),s.map,s.mode,s.scenario))count[type]=(count[type]||0)+1;return count;}
function startWave(s){
 if(s.phase!=='build'||s.wave>=s.totalWaves)return false;
 s.relicChoices=[];s.echoes=[];if(s.hero)delete s.hero.sealTime;for(const t of s.towers){delete t.timeLock;delete t.aikoRange;if(t.type==='moon'){delete t.focusId;delete t.focusHits;}}s.wave++;s.waveReport=null;s.waveStart={kills:s.kills,lives:s.lives,elapsed:s.elapsed,bounty:0};s.phase='wave';s.spawnQueue=waveQueue(s.wave,s.map,s.mode,s.scenario);s.spawnTimer=.48;s.notice=s.wave===s.totalWaves?'FINAL WAVE — '+(ENEMIES[s.spawnQueue.findLast(isBoss)]?.name||'Boss')+' incoming!':'Wave '+s.wave+' incoming!';return true;
}
function relicPreview(s,key,cell){
 if(!s||s.phase!=='build'||!s.relicChoices.includes(key)||!Object.hasOwn(RELICS,key))return null;
 const after={...s,relics:[...s.relics,key]},t=towerAt(s,cell)||s.towers[0];
 if(key==='ward')return {kind:'shrine',before:s.lives,after:Math.min(s.maxLives,s.lives+4)};
 if(key==='bounty')return {kind:'bounty',before:Math.round(ENEMIES.scout.bounty*(1+.18*countRelic(s,'bounty'))),after:Math.round(ENEMIES.scout.bounty*(1+.18*countRelic(after,'bounty')))};
 if(key==='hero'&&s.hero)return {kind:'hero',name:HEROES[s.hero.type].name,before:heroCombatStats(s.hero,s),after:heroCombatStats(s.hero,after)};
 if(t&&['fury','haste','reach'].includes(key))return {kind:key,name:TOWERS[t.type].name,before:stats(t,s),after:stats(t,after)};
 return null;
}
function chooseRelic(s,key){if(s.phase!=='build'||!s.relicChoices.includes(key)||!RELICS[key])return false;s.relicAwarded.push(s.wave);s.relics.push(key);s.relicChoices=[];if(key==='ward')s.lives=Math.min(s.maxLives,s.lives+4);s.notice=RELICS[key].name+' acquired!';return true;}
function startingVitals(s,type,wave){const b=ENEMIES[type],factor=MAPS[s.map].scale*DIFFICULTIES[s.difficulty].hp*(1+.125*(wave-1))*(s.mode==='survival'?Math.pow(1.045,Math.min(wave,200)):1);const hp=Math.round(b.hp*factor*modifier(wave,s.totalWaves).hp),shield=Math.round(((b.shield||0)+(MAPS[s.map].theme==='void'&&['armor','boss','shield'].includes(type)?22:0))*factor);return {hp,shield};}
function waveIntel(s){
 if(s.phase!=='build'||s.wave>=s.totalWaves)return null;
 const wave=s.wave+1,counts=wavePreview(s),groups=Object.entries(counts).map(([type,count])=>({type,count,...startingVitals(s,type,wave)}));
 return {wave,total:groups.reduce((n,g)=>n+g.count,0),groups};
}
function makeEnemy(s,type,progress=0){
 const {hp,shield}=startingVitals(s,type,s.wave);
 return {id:s.nextId++,type,hp,maxHp:hp,shield,maxShield:shield,progress,slow:0,freeze:0,burn:0,burnDps:0,healCd:2,phase:0,flash:0};
}
function point(s,e){const p=s.path,idx=Math.min(p.length-2,Math.max(0,Math.floor(e.progress))),f=Math.max(0,Math.min(1,e.progress-idx));return {x:p[idx][0]+(p[idx+1][0]-p[idx][0])*f+.5,y:p[idx][1]+(p[idx+1][1]-p[idx][1])*f+.5};}
// The lantern shields ordinary allies, never bosses or other wardens. Nearby auras do not stack.
function wardSource(s,e,position){
 if(e.hp<=0||isBoss(e.type)||e.type==='warden')return null;
 const p=position||point(s,e);
 return s.enemies.find(a=>a.type==='warden'&&a.hp>0&&!(a.freeze>0)&&!(a.wardMuted>0)&&dist(p,point(s,a))<=WARD_RADIUS)||null;
}
function mirrorGuards(s,boss){
 return boss.type==='empress'&&boss.mirrorAwakened?s.enemies.filter(e=>e.type==='reflection'&&e.ownerId===boss.id&&e.hp>0):[];
}
const MOTH_VEIL_RADIUS=2.4,MOTH_REDUCTION=.3;
function mothVeiled(s,e){
 return e.type==='moth'&&e.hp>0&&(!s.hero||dist(xy(s.hero.cell),point(s,e))>MOTH_VEIL_RADIUS);
}
// A Lattice Sentinel's formation protects only itself; isolated or frozen it is exposed.
function latticeGuarded(s,e){
 if(e.type!=='lattice'||e.hp<=0||e.freeze>0)return false;
 const p=point(s,e);
 return s.enemies.some(a=>a!==e&&a.hp>0&&a.type!=='lattice'&&!isBoss(a.type)&&dist(p,point(s,a))<=1.05);
}
const glassLinks=(s,boss)=>boss.type==='glassharbinger'&&boss.glassCharge>0?s.enemies.filter(e=>e.hp>0&&e.shield>0&&boss.glassLinks?.includes(e.id)):[];
const glassLinked=(e,s)=>s.enemies.some(b=>b.hp>0&&glassLinks(s,b).includes(e));
const dragonFrosted=e=>!isBoss(e.type)&&e.hp>0&&e.dragonFrost>0&&!(e.burn>0);
const rimeGuarded=e=>e.type==='rime'&&e.hp>0&&(e.slow>0||e.freeze>0)&&!(e.burn>0);
function hurt(s,e,amount,pierce=0,bypass=false,shieldMultiplier=1){
 if(e.hp<=0)return 0;
 let hit=amount*(1-(ENEMIES[e.type].armor||0)*(1-pierce)),used=0;
 if(!bypass&&wardSource(s,e))hit*=1-WARD_REDUCTION;
 if(!bypass&&mothVeiled(s,e))hit*=1-MOTH_REDUCTION;
 if(!bypass&&latticeGuarded(s,e))hit*=.75;
 if(!bypass&&rimeGuarded(e))hit*=.65;
 if(!bypass&&dragonFrosted(e))hit*=.75;
 if(!bypass&&e.type==='empress'&&mirrorGuards(s,e).length)hit*=1-MIRROR_REDUCTION;
 if(!bypass&&(e.shield||0)>0){used=Math.min(e.shield,hit*shieldMultiplier);e.shield-=used;hit=Math.max(0,hit-used/shieldMultiplier);}
 if(e.type==='sovereign'&&e.jadeCharge>0)e.jadeDamage=(e.jadeDamage||0)+Math.min(Math.max(0,e.hp),hit);
 if(e.type==='scarab'&&(hit>0||used>0))e.shellDelay=2.5;
 e.hp-=hit;e.flash=.13;if(e.type==='husk'&&e.hp<=0&&e.burn>0)e.charred=true;return Math.round(hit+used);
}
function effect(s,f){if(s.effects.length<160)s.effects.push(f);}
function defeatEffect(s,e){
 const style=isBoss(e.type)?'eclipse':e.freeze>0?'ice':
  ['phantom','wraith','swift'].includes(e.type)?'mist':
  ['armor','titan','shield','warden','husk','splinter','reflection','scarab','cinder','ram','stalker'].includes(e.type)?'shards':e.type==='healer'?'runes':'ember';
 const duration=style==='eclipse'?.8:style==='mist'?.48:.38;
 // Give the boss finale priority, without exceeding the global effects limit.
 if(style==='eclipse'&&s.effects.length>=160)s.effects.shift();
 effect(s,{to:point(s,e),kind:'defeat',style,duration,ttl:duration,seed:e.id,
  color:style==='ice'?'#b5eeff':ENEMIES[e.type].color});
}
function hitFx(s,e,amount,color){if(amount>=25)effect(s,{to:point(s,e),kind:'number',amount,color,ttl:.5});}
function burn(e,dps,duration){e.burn=Math.max(e.burn||0,duration);e.burnDps=Math.max(e.burnDps||0,dps);}
const briarLinked=(e,s)=>e.type==='briar'&&e.hp>0&&s.enemies.some(b=>b.type==='briarqueen'&&b.hp>0&&b.briarCharge>0&&b.id===e.briarOwner&&b.briarLinkId===e.id);
const lunarVeiled=e=>e.type==='lunar'&&e.hp>0&&e.lunarVeil>0;
const phaseVeiled=e=>e.type==='stalker'&&e.hp>0&&e.phaseVeil>0;
function select(s,origin,range,target='first',allowVeiled=false){const es=s.enemies.filter(e=>e.hp>0&&(allowVeiled||(!phaseVeiled(e)&&!lunarVeiled(e)))&&dist(origin,point(s,e))<=range);
 if(target==='linked'){const links=new Set(s.enemies.filter(b=>b.type==='glassharbinger'&&b.hp>0&&b.glassCharge>0).flatMap(b=>b.glassLinks||[]));const score=e=>e.shield>0&&links.has(e.id)?2:isBoss(e.type)?1:0;return es.sort((a,b)=>score(b)-score(a)||b.progress-a.progress);}
 if(target==='repairable'){const score=e=>!isBoss(e.type)&&e.maxShield>0?(repairBlocked(e)?1:2):0;return es.sort((a,b)=>score(b)-score(a)||b.progress-a.progress);}
 if(target==='crown'){const score=e=>briarLinked(e,s)?2:supportEnemy(e.type)?1:0;return es.sort((a,b)=>score(b)-score(a)||b.progress-a.progress);}
 if(target==='support'){return es.sort((a,b)=>Number(supportEnemy(b.type))-Number(supportEnemy(a.type))||b.progress-a.progress);}
 if(target==='healer'||target==='warden'||target==='binder'||target==='boss'||target==='shielded'||target==='nullscribe'||target==='chilled'||target==='burning'||target==='twilight'||target==='etched'){
  const matches=e=>target==='boss'?isBoss(e.type):target==='shielded'?(e.shield||0)>0:target==='chilled'?(e.slow>0||e.freeze>0):target==='burning'?e.burn>0:target==='twilight'?e.burn>0&&(e.slow>0||e.freeze>0):target==='etched'?etcherMarked(e):e.type===target;
  return es.sort((a,b)=>(Number(matches(b))-Number(matches(a)))||b.progress-a.progress);
 }
 const sort=target==='strong'?(a,b)=>b.hp+(b.shield||0)-a.hp-(a.shield||0):target==='weak'?(a,b)=>a.hp+(a.shield||0)-b.hp-(b.shield||0):target==='near'?(a,b)=>dist(origin,point(s,a))-dist(origin,point(s,b)):(a,b)=>b.progress-a.progress;return es.sort(sort);}
// Read-only projection uses the same selector and current range as the real attack.
function guardianTargetPreview(s,t,details=false){
 if(!s||!t||s.phase!=='wave')return null;
 const candidates=select(s,xy(t.cell),stats(t,s).range,t.target);
 const e=candidates[0],v={count:candidates.length,type:e?.type||null};
 if(!details||!e)return v;
 const conditions=[];
 if(e.burn>0)conditions.push('Burning');
 if(e.freeze>0)conditions.push('Frozen');else if(e.slow>0)conditions.push('Slowed');
 if(rimeGuarded(e))conditions.push('Rime armor');
 if(dragonFrosted(e))conditions.push('Breath armor');
 if(latticeGuarded(s,e))conditions.push('Lattice guard');
 if(wardSource(s,e))conditions.push('Lantern ward');
 if(repairBlocked(e))conditions.push('Shield repair blocked');
 if(glassLinked(e,s))conditions.push('Harbinger link');
 if(briarLinked(e,s))conditions.push('Briar crown link');
 if(mothVeiled(s,e))conditions.push('Astral veil');
 if(e.type==='empress'&&mirrorGuards(s,e).length)conditions.push('Reflection ward');
 if(etcherMarked(e))conditions.push('Moon Etcher mark');
 if(opalWarded(e))conditions.push('Opal Ward');
 if(t.type==='oath'&&bossCharging(e))conditions.push('Oathbreaker bonus +60%');
 if(t.type==='opalspear'&&etcherMarked(e))conditions.push('Opal Spear bonus +50%');
 if(e.type==='prismoracle'&&e.oracleCharge>0){const role=TOWER_ROLES[t.type],label=role[0].toUpperCase()+role.slice(1);conditions.push('Threefold '+label+' role '+((e.oracleRoles||[]).includes(role)?'already hit':t.timeLock>0?'needed · locked':'needed'));}
 if(t.type==='hunter'&&supportEnemy(e.type))conditions.push('Hunter bonus +80%');
 if(t.type==='netter'&&rushEnemy(e))conditions.push('Netter bonus +50%');
 if(t.type==='twilight'&&e.burn>0&&(e.slow>0||e.freeze>0))conditions.push('Twilight bonus +80%');
 if(t.type==='gate'&&e.progress>=s.path.length-4)conditions.push('Gate bonus +75%');
 if(t.type==='cinderblade'&&e.burn>0)conditions.push('Cinder bonus +45%');
 if(t.type==='glacier'&&(e.slow>0||e.freeze>0))conditions.push('Glacier bonus +50%');
 return {...v,hp:Math.ceil(e.hp),shield:Math.ceil(e.shield||0),conditions};
}
function reefChorusTiles(s){
 const boss=s?.enemies?.find(e=>e.type==='reefking'&&e.hp>0&&e.reefCharge>0);
 if(!boss)return null;
 const p=point(s,boss),tiles=new Uint8Array(COLS*ROWS);
 for(const t of s.towers){
  if(boss.reefSources?.includes(t.id)){tiles[t.cell]=2;continue;}
  if(!(t.timeLock>0)&&!TOWERS[t.type].echoDelay&&pearlSource(s,t)&&dist(xy(t.cell),p)<=stats(t,s).range)tiles[t.cell]=1;
 }
 return tiles;
}
function abyssSafeTiles(s){
 if(!s?.hero||s.phase!=='wave')return null;
 const active=s.enemies.filter(e=>e.type==='leviathan'&&e.hp>0&&e.abyssCharge>0);
 if(!active.length)return null;
 const positions=active.map(e=>point(s,e)),safe=new Uint8Array(COLS*ROWS);
 for(let i=0;i<safe.length;i++)safe[i]=positions.every(p=>dist(xy(i),p)>2.6)?1:0;
 return safe;
}
function moveHero(s,cell){const h=s.hero;if(!h||!validCell(cell)||!['build','wave'].includes(s.phase))return 'Hero unavailable.';if(s.phase==='wave'&&h.moveCd>0)return 'Hero movement cooling down.';h.cell=cell;h.moveCd=s.phase==='wave'?3:0;s.notice=HEROES[h.type].name+' repositioned.';return '';}
const STORM_MARK_TIME=4,STORM_MARK_BONUS=1.15;
const heroSkillRadius=h=>h.type==='yuki'?2.25:2.1;
const heroSkillReady=s=>!!s.hero&&s.phase==='wave'&&!s.paused&&s.hero.skillCd<=0;
function heroSkillArea(s){
 if(!heroSkillReady(s))return null;
 const radius=heroSkillRadius(s.hero),counts=new Uint16Array(COLS*ROWS);
 for(const e of s.enemies){
  if(e.hp<=0)continue;
  const p=point(s,e);
  for(let y=Math.max(0,Math.ceil(p.y-radius-.5));y<=Math.min(ROWS-1,Math.floor(p.y+radius-.5));y++){
   for(let x=Math.max(0,Math.ceil(p.x-radius-.5));x<=Math.min(COLS-1,Math.floor(p.x+radius-.5));x++){
    if(dist(p,{x:x+.5,y:y+.5})<=radius)counts[y*COLS+x]++;
   }
  }
 }
 return counts;
}
function hanaSupportArea(s){
 if(s.hero?.type!=='hana'||!heroSkillReady(s))return null;
 const enemies=heroSkillArea(s),counts=new Uint16Array(COLS*ROWS);
 for(let i=0;i<counts.length;i++)if(enemies[i]>0){const o=xy(i);counts[i]=s.towers.filter(t=>t.cooldown>0&&dist(o,xy(t.cell))<=heroSkillRadius(s.hero)).length;}
 return counts;
}
function aikoSupportArea(s){
 if(s.hero?.type!=='aiko'||!heroSkillReady(s))return null;
 const enemies=heroSkillArea(s),counts=new Uint16Array(COLS*ROWS);
 for(let i=0;i<counts.length;i++)if(enemies[i]>0){const o=xy(i);counts[i]=s.towers.filter(t=>dist(o,xy(t.cell))<=heroSkillRadius(s.hero)).length;}
 return counts;
}
function heroRankProgress(total){
 const xp=Number.isFinite(total)?Math.max(0,total):0;
 const rank=Math.min(20,1+Math.floor(Math.sqrt(xp/100)));
 const start=(rank-1)**2*100,target=rank<20?rank**2*100:null;
 return {xp,rank,start,target,remaining:target===null?0:target-xp};
}
function heroAttackFactorAt(s,cell){return s?.hero&&validCell(cell)?(pathTerrainAt(s,cell)?.heroAttack||1):1;}
function heroCombatStats(h,s=null){
 const spec=HEROES[h.type],level=h.level||1;
 const equipment=1+((h.rank||1)-1)*.035+(h.gear||0)*.08+(h.loot||0)*.035;
 const relic=1+.2*countRelic(s,'hero');
 const skillMultiplier=(1+.12*(h.skills?.magic||0))*(1+(level-1)*.18)*equipment*relic;
 return {attackDamage:spec.damage*(1+.10*(h.skills?.attack||0))*(1+.22*(level-1))*equipment*relic*heroAttackFactorAt(s,h.cell),
  skillDamage:spec.skillDamage*skillMultiplier,skillMultiplier,skillCooldown:spec.cooldown*(1-.06*(h.skills?.support||0))};
}
function heroSkill(s,cell){
 const h=s.hero;if(!heroSkillReady(s)||!validCell(cell))return 'Skill unavailable.';
 const spec=HEROES[h.type],origin=xy(cell),targets=s.enemies.filter(e=>e.hp>0&&dist(origin,point(s,e))<=heroSkillRadius(h));
 if(!targets.length)return 'Target a group of enemies.';
 const power=heroCombatStats(h,s);
 let interrupted=false;
 for(const e of targets){const ward=opalWarded(e),marked=etcherMarked(e);hitFx(s,e,hurt(s,e,power.skillDamage*(ward?.4:1)*(marked?TOWERS.etcher.skillBonus:1),1,h.type==='ren'),spec.color);if(marked){e.etcherTime=0;if(e.type==='sphinx'&&e.sphinxCharge>0&&e.hp>0){e.sphinxCharge=0;e.sphinxRecover=1.2;e.sphinxBroken=true;if(s.scenario==='sphinxTrial'&&s.practiceStats)s.practiceStats.sphinxRiddles++;effect(s,{to:point(s,e),kind:'wardMuted',color:'#e9ddff',ttl:.65,radius:1.5});s.sphinxNotice='Opal riddle shattered by a marked hero skill!';}if(s.scenario==='opalEtching'&&s.practiceStats)s.practiceStats.etcherSkills++;}if(ward){e.opalWardSpent=true;effect(s,{to:point(s,e),kind:'wardMuted',color:'#d9eeff',ttl:.5,radius:.7});}if(h.type==='yuki'&&e.hp>0){e.freeze=2.8;e.slow=4;e.frostSigil=true;if(s.scenario==='silentArchive'&&s.practiceStats&&e.type==='nullscribe'&&!e.scribeFrozen){e.scribeFrozen=true;s.practiceStats.frozenScribes++;}}if(h.type==='akira'&&e.hp>0){burn(e,22*power.skillMultiplier,4);e.dragonEmber=4;}if(h.type==='ren'&&e.hp>0)e.stormMark=STORM_MARK_TIME;
  if(h.type==='sora'&&e.hp>0){e.slow=Math.max(e.slow||0,1.4);if(canPush(e)){const impact=point(s,e);e.progress=Math.max(0,e.progress-.85);e.pushGuard=3;if(s.scenario==='windGate'&&s.practiceStats&&e.type==='hound'&&!e.soraCounted){e.soraCounted=true;s.practiceStats.soraHounds++;}effect(s,{to:impact,kind:'galePush',color:spec.color,ttl:.38,radius:.6});}}
  if(e.eclipseCharge>0){e.eclipseCharge=0;interrupted=true;}
 }
 let supported=0;if(h.type==='hana')for(const t of s.towers){if(t.cooldown>0&&dist(origin,xy(t.cell))<=heroSkillRadius(h)){t.cooldown*=.5;supported++;if(s.scenario==='lotusRelay'&&s.practiceStats&&!t.hanaCounted){t.hanaCounted=true;s.practiceStats.hanaAccelerated++;}}}
 let woven=0;if(h.type==='aiko')for(const t of s.towers){if(dist(origin,xy(t.cell))<=heroSkillRadius(h)){t.aikoRange=Math.max(t.aikoRange||0,4);woven++;}}
 const stepped=h.type==='mira'&&h.moveCd>0&&!(h.graspLock>0);if(stepped){h.moveCd=0;if(s.scenario==='riptideRun'&&s.practiceStats)s.practiceStats.miraRefreshes++;}
 h.skillCd=power.skillCooldown;effect(s,{to:origin,kind:'heroSkill',actor:h.type,color:spec.color,ttl:.7,radius:heroSkillRadius(h)});s.notice=spec.skill+' unleashed!';
 if(h.type==='ren'){const marked=targets.filter(e=>e.hp>0).length;if(marked)s.notice+=' '+marked+' marked for guardian attacks.';}if(h.type==='aiko'&&woven)s.notice+=' '+woven+' guardian ranges woven.';if(h.type==='hana'&&supported)s.notice+=' '+supported+' guardian attacks accelerated.';if(stepped)s.notice+=' Movement refreshed.';else if(h.type==='mira'&&h.graspLock>0)s.notice+=' Tidal Grasp still locks movement.';if(interrupted)s.notice+=' Eclipse Ward interrupted!';if(s.sphinxNotice){s.notice+=' '+s.sphinxNotice;delete s.sphinxNotice;}return '';
}
const EMBER_RADIUS=1.1,EMBER_DAMAGE=24;
function releaseEmber(s,enemy,impact){
 if(!(enemy.dragonEmber>0))return;
 const neighbors=s.enemies.filter(e=>e!==enemy&&e.hp>0).map(e=>({e,d:dist(impact,point(s,e))}))
  .filter(({d})=>d<=EMBER_RADIUS).sort((a,b)=>a.d-b.d||a.e.id-b.e.id).slice(0,3);
 if(!neighbors.length)return;
 enemy.dragonEmber=0;
 for(const {e} of neighbors)hitFx(s,e,hurt(s,e,EMBER_DAMAGE,0),'#ffc078');
 effect(s,{to:impact,kind:'emberSplash',color:'#ff9b6b',ttl:.4,radius:EMBER_RADIUS});
}
function registerOracleHit(e,role,dealt){
 if(e.type==='prismoracle'&&e.oracleCharge>0&&dealt>0&&['damage','control','support'].includes(role)){
  e.oracleRoles=e.oracleRoles||[];if(!e.oracleRoles.includes(role))e.oracleRoles.push(role);
 }
}
function aimAttack(s,t,dt){
 if(t.timeLock>0){t.timeLock=Math.max(0,t.timeLock-dt);return;}
 t.cooldown=Math.max(0,t.cooldown-dt);if(t.cooldown>0)return;
 const spec=stats(t,s),origin=xy(t.cell),candidates=select(s,origin,spec.range,t.target);if(!candidates.length)return;
 const target=candidates[0],p=point(s,target);t.cooldown=spec.interval;t.aim=p;
 let moonBonus=1;
 if(t.type==='moon'){
  if(t.focusId!==target.id){t.focusId=target.id;t.focusHits=0;}
  t.focusHits=(t.focusHits||0)+1;
  if(t.focusHits===3){moonBonus=2;t.focusHits=0;effect(s,{to:p,kind:'heroSkill',color:spec.color,ttl:.32,radius:.55});}
 }
 if(spec.echoDelay){
  s.echoes.push({to:p,ttl:spec.echoDelay,radius:spec.splash,slow:spec.echoSlow,damage:spec.damage,
   pierce:spec.pierce,shieldMultiplier:spec.shieldMultiplier,source:t.id,role:TOWER_ROLES[t.type],color:spec.color});
  effect(s,{from:origin,to:p,color:spec.color,kind:'bell',ttl:.25});
  return;
 }
 let hits=[target];
 if(t.type==='tide')hits=s.enemies.filter(e=>e.hp>0&&dist(p,point(s,e))<=spec.splash);
 if(t.type==='nova'||t.type==='phoenix')hits=s.enemies.filter(e=>e.hp>0&&dist(p,point(s,e))<=spec.splash);
 if(t.type==='thunder'){
  hits=[target];let from=target;
  for(let n=1;n<(t.spec==='spread'?5:3);n++){const next=s.enemies.filter(e=>e.hp>0&&!hits.includes(e)&&dist(point(s,from),point(s,e))<=1.7).sort((a,b)=>dist(point(s,from),point(s,a))-dist(point(s,from),point(s,b)))[0];if(!next)break;effect(s,{from:point(s,from),to:point(s,next),color:spec.color,kind:'thunder',ttl:.28});hits.push(next);from=next;}
 }
 for(let i=0;i<hits.length;i++){
  const e=hits[i],shatter=e.frostSigil&&e.freeze>0;
  const chilled=spec.chilledBonus&&(e.slow>0||e.freeze>0),kindled=spec.burnBonus&&e.burn>0;
  const gateBonus=spec.gateBonus&&e.progress>=s.path.length-4?spec.gateBonus:1;
  if(gateBonus>1&&e.type==='ram'&&s.scenario==='lastStand'&&s.practiceStats&&!e.gateCounted){e.gateCounted=true;s.practiceStats.gateRams++;}
  const twilightBonus=spec.twilightBonus&&e.burn>0&&(e.slow>0||e.freeze>0)?spec.twilightBonus:1;
  if(twilightBonus>1&&s.scenario==='twilightForge'&&s.practiceStats&&!e.twilightCounted){e.twilightCounted=true;s.practiceStats.twilightHits++;}
  const rushing=spec.rushBonus&&rushEnemy(e);
  const markedBonus=spec.etcherBonus&&etcherMarked(e)?spec.etcherBonus:1;
  const damage=markedBonus*(spec.bossChargeBonus&&bossCharging(e)?spec.bossChargeBonus:1)*(rushing?spec.rushBonus:1)*(spec.supportBonus&&supportEnemy(e.type)?spec.supportBonus:1)*twilightBonus*gateBonus*(chilled?spec.chilledBonus:1)*(kindled?spec.burnBonus:1)*moonBonus*spec.damage*(t.type==='thunder'?Math.pow(.76,i):1)*(e.stormMark>0?STORM_MARK_BONUS:1)*(shatter?1.25:1);
  if(shatter){e.frostSigil=false;effect(s,{kind:'defeat',style:'ice',to:point(s,e),color:'#b5eeff',ttl:.32,duration:.32,seed:e.id});}
  if(spec.wardBreakTime&&e.type==='warden'){
   if(!(e.wardMuted>0))effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.38,radius:.55});
   e.wardMuted=Math.max(spec.wardBreakTime,e.wardMuted||0);
  }
  if(t.type==='tide'){e.courierHaste=0;e.solarHaste=0;e.slow=Math.max(e.slow||0,spec.tideSlow);}
  const shieldBefore=e.shield||0;
  const dealt=hurt(s,e,damage*guardianHitMultiplier(e,t.id)*harmonicMultiplier(e,t.id),spec.pierce,false,spec.shieldMultiplier);
  registerChronoHit(e,t.id,dealt);
  registerOracleHit(e,TOWER_ROLES[t.type],dealt);
  if(markedBonus>1&&dealt>0){effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.3,radius:.45});
   if(s.scenario==='opalVanguard'&&s.practiceStats&&!e.opalspearCounted){e.opalspearCounted=true;s.practiceStats.opalspearHits++;}
  }
  if(s.scenario==='beaconNetwork'&&s.practiceStats&&i===0&&t.aikoRange>0&&dealt>0&&dist(origin,point(s,e))>spec.range/1.2+1e-8)s.practiceStats.aikoExtendedHits++;
  if(s.scenario==='oathWatch'&&s.practiceStats&&spec.bossChargeBonus&&bossCharging(e)&&dealt>0)s.practiceStats.oathChargeHits++;
  if(e.type==='reefking'&&e.reefCharge>0&&dealt>0&&pearlSource(s,t)){e.reefSources=e.reefSources||[];if(!e.reefSources.includes(t.id))e.reefSources.push(t.id);}
  if(spec.netTime&&e.hp>0&&(rushing||(e.type==='thorncharger'&&!e.thornSpent&&shieldBefore>0&&e.shield<=0))){e.slow=Math.max(e.slow||0,spec.netTime);effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.4,radius:.65});}
  if(kindled&&dealt>0){effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.28,radius:.45});if(s.scenario==='rimeForge'&&s.practiceStats&&e.type==='rime'&&!e.cinderCounted){e.cinderCounted=true;s.practiceStats.burningRime++;}}
  if(chilled&&dealt>0){effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.28,radius:.4});if(s.scenario==='chillFormation'&&s.practiceStats&&e.type==='lattice'&&!e.glacierCounted){e.glacierCounted=true;s.practiceStats.chilledLattice++;}}
  if(s.scenario==='moonlitSiege'&&s.practiceStats&&t.type==='moon'&&moonBonus===2&&dealt>0&&!e.moonCounted){e.moonCounted=true;s.practiceStats.moonStrikes++;}
  if(s.scenario==='jadeBastion'&&s.practiceStats&&e.type==='scarab'&&dealt>0&&!e.sunCounted&&auraSource(s,t)){e.sunCounted=true;s.practiceStats.sunScarabs++;}
  if(spec.pushRecovery&&e.hp>0&&e.pushGuard>0){e.pushGuard=Math.max(0,e.pushGuard-spec.pushRecovery);effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.32,radius:.45});}
  if(spec.repairBlockTime&&e.hp>0&&!isBoss(e.type)&&e.maxShield>0){e.repairBlock=Math.max(spec.repairBlockTime,e.repairBlock||0);effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.3,radius:.45});}
  if(spec.silenceTime&&e.hp>0&&['binder','leech','nullscribe','glassmender','purifier','briar','undertow','siren','devourer'].includes(e.type)){e.sealMuted=Math.max(spec.silenceTime,e.sealMuted||0);effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.38,radius:.55});}
  if(t.type==='quill'&&e.hp>0)e.scribeTime=spec.scribeTime;
  if(spec.skillMarkTime&&e.hp>0){e.etcherTime=Math.max(e.etcherTime||0,spec.skillMarkTime);if(opalWarded(e)){e.opalWardSpent=true;if(s.scenario==='opalEtching'&&s.practiceStats)s.practiceStats.opalEtched++;effect(s,{to:point(s,e),kind:'wardMuted',color:spec.color,ttl:.45,radius:.7});}}
  if(t.type==='harp'&&e.hp>0){e.harpSource=t.id;e.harpTime=spec.harmonicTime;}
  hitFx(s,e,dealt,spec.color);
  if(i===0)releaseEmber(s,e,p);
  if(t.type==='frost')e.slow=Math.max(e.slow||0,t.spec==='spread'?3:2);
  if(t.type==='flame')burn(e,spec.damage*.37,3.2);
  if(t.type==='phoenix')burn(e,spec.damage*.4,spec.fireDuration);
  const push=spec.push||(spec.breakPush&&shieldBefore>0&&!(e.shield>0)&&e.hp>0?spec.breakPush:0);
  if(push&&canPush(e)){
   const beforePush=e.progress;
   e.progress=Math.max(0,e.progress-push);e.pushGuard=spec.pushGuard;
   if(s.scenario==='anchorBreak'&&s.practiceStats&&t.type==='rift'&&e.type==='anchor'&&e.progress<beforePush&&!e.riftCounted){e.riftCounted=true;s.practiceStats.riftAnchors++;}
   if(s.scenario==='galeRun'&&s.practiceStats&&e.type==='hound'&&!e.galeCounted){e.galeCounted=true;s.practiceStats.houndsPushed++;}
   effect(s,{to:p,kind:'galePush',color:spec.color,ttl:.38,radius:.6});
  }
 }
 effect(s,{from:origin,to:p,color:spec.color,kind:t.type,ttl:.25,radius:['nova','tide','phoenix'].includes(t.type)?spec.splash:0});
}
function stepEchoes(s,dt){
 if(!s.echoes.length)return;
 s.echoes=s.echoes.filter(echo=>{
  echo.ttl-=dt;if(echo.ttl>1e-8)return true;
  const {to,radius,slow,damage,pierce,shieldMultiplier,color,source}=echo;
  for(const e of s.enemies){
   if(e.hp<=0||dist(to,point(s,e))>radius)continue;
   const shatter=e.frostSigil&&e.freeze>0;
   if(shatter){e.frostSigil=false;effect(s,{kind:'defeat',style:'ice',to:point(s,e),color:'#b5eeff',ttl:.32,duration:.32,seed:e.id});}
   const dealt=hurt(s,e,damage*(e.stormMark>0?STORM_MARK_BONUS:1)*(shatter?1.25:1)*guardianHitMultiplier(e,source)*harmonicMultiplier(e,source),pierce,false,shieldMultiplier);
   registerChronoHit(e,source,dealt);registerOracleHit(e,echo.role,dealt);hitFx(s,e,dealt,color);
   if(e.hp>0)e.slow=Math.max(e.slow||0,slow);
  }
  effect(s,{to,radius,color,kind:'bellEcho',ttl:.44});
  return false;
 });
}
const LEECH_RADIUS=1.6,LEECH_RECOVERY=.6;
const leechActive=e=>e.type==='leech'&&e.hp>0&&!(e.freeze>0)&&!(e.sealMuted>0);
const undertowActive=e=>e.type==='undertow'&&e.hp>0&&!(e.freeze>0)&&!(e.sealMuted>0);
function heroUndertowSource(s,cell=s.hero?.cell){
 if(!s.hero||!validCell(cell))return null;
 const pos=xy(cell);
 return s.enemies.find(e=>undertowActive(e)&&dist(pos,point(s,e))<=1.5)||null;
}
function heroAnchorSource(s,cell=s.hero?.cell){
 if(!s.hero||!validCell(cell))return null;
 const pos=xy(cell);
 return s.towers.find(t=>t.type==='tidelantern'&&!(t.timeLock>0)&&dist(pos,xy(t.cell))<=TOWERS.tidelantern.anchorRadius)||null;
}
function heroMovementRecovery(s){return heroUndertowSource(s)&&!heroAnchorSource(s)?.65:1;}
function heroLeechSource(s,cell=s.hero?.cell){
 if(!s.hero||!validCell(cell))return null;
 const position=xy(cell);
 return s.enemies.find(e=>leechActive(e)&&dist(position,point(s,e))<=LEECH_RADIUS)||null;
}
function heroWeaverSource(s,cell=s.hero?.cell){
 if(!s.hero||!validCell(cell))return null;
 const position=xy(cell);
 return s.towers.find(t=>t.type==='weaver'&&dist(position,xy(t.cell))<=TOWERS.weaver.heroAuraRadius)||null;
}
function heroRecoveryAt(s,cell){
 if(!s.hero||!validCell(cell))return 1;
 if(s.hero.sealTime>0)return 0;
 return (pathTerrainAt(s,cell)?.heroRecovery||1)*(heroLeechSource(s,cell)?LEECH_RECOVERY:1)*(heroWeaverSource(s,cell)?TOWERS.weaver.heroAuraRecovery:1);
}
function heroRecovery(s){return heroRecoveryAt(s,s.hero?.cell);}
function stepHero(s,dt){
 const h=s.hero;if(!h)return;
 if(h.sealTime>0)h.sealTime=Math.max(0,h.sealTime-dt);
 const recovery=heroRecovery(s);
 if(s.scenario==='undertowRelay'&&s.practiceStats&&h.moveCd>0&&heroUndertowSource(s)&&heroAnchorSource(s))s.practiceStats.undertowProtectedTime+=Math.min(dt,h.moveCd);
 if(s.scenario==='runeWatch'&&s.practiceStats&&h.skillCd>0&&heroWeaverSource(s)&&!heroLeechSource(s))s.practiceStats.weaverTime+=Math.min(dt,h.skillCd/recovery);
 if(h.graspLock>0)h.graspLock=Math.max(0,h.graspLock-dt);
 h.cooldown=Math.max(0,h.cooldown-dt);h.skillCd=Math.max(0,h.skillCd-dt*recovery);h.moveCd=Math.max(0,h.moveCd-dt*heroMovementRecovery(s));if(h.cooldown>0)return;
 const b=HEROES[h.type],o=xy(h.cell),candidate=select(s,o,b.range+.14*(h.level-1),'first',true)[0];if(!candidate)return;
 h.cooldown=b.interval;const p=point(s,candidate);h.aim=p;const marked=scribeMarked(candidate);const dealt=hurt(s,candidate,heroCombatStats(h,s).attackDamage*(marked?TOWERS.quill.heroBonus:1),.7);if(marked)candidate.scribeTime=0;registerHeroHit(s,candidate,dealt);hitFx(s,candidate,dealt,b.color);if(h.type==='yuki')candidate.slow=Math.max(candidate.slow||0,1.5);effect(s,{from:o,to:p,color:b.color,kind:'hero',ttl:.25});
}
function step(s,dt){
 if(s.phase!=='wave'||s.paused||!Number.isFinite(dt)||dt<=0)return;dt=Math.min(dt,.1);s.elapsed+=dt;s.effects=s.effects.filter(f=>(f.ttl-=dt)>0);
 s.spawnTimer-=dt;while(s.spawnQueue.length&&s.spawnTimer<=0){s.enemies.push(makeEnemy(s,s.spawnQueue.shift()));s.spawnTimer+=Math.max(.30,.84-s.wave*.038);}
 for(const e of s.enemies){if(e.phaseRevealed>0)e.phaseRevealed=Math.max(0,e.phaseRevealed-dt);if(e.repairBlock>0)e.repairBlock=Math.max(0,e.repairBlock-dt);if(e.dragonFrost>0)e.dragonFrost=Math.max(0,e.dragonFrost-dt);if(e.wardMuted>0)e.wardMuted=Math.max(0,e.wardMuted-dt);if(e.sealMuted>0)e.sealMuted=Math.max(0,e.sealMuted-dt);if(e.harpTime>0)e.harpTime=Math.max(0,e.harpTime-dt);if(e.etcherTime>0)e.etcherTime=Math.max(0,e.etcherTime-dt);if(e.scribeTime>0)e.scribeTime=Math.max(0,e.scribeTime-dt);if(e.pushGuard>0)e.pushGuard=Math.max(0,e.pushGuard-dt);}
 stepEchoes(s,dt);
 for(const t of s.towers)if(t.type==='beacon'&&!(t.timeLock>0)){
  const origin=xy(t.cell);
  for(const e of s.enemies)if(phaseVeiled(e)&&dist(origin,point(s,e))<=TOWERS.beacon.revealRadius){
   e.phaseVeil=0;e.phaseRevealed=.55;if(s.scenario==='moonwatch'&&s.practiceStats&&!e.moonwatchCounted){e.moonwatchCounted=true;s.practiceStats.stalkersRevealed++;}s.notice='Moon Beacon revealed a Phase Stalker!';
   effect(s,{to:point(s,e),kind:'wardMuted',color:'#cbd7ff',ttl:.45,radius:.8});
  }
 }
 if(s.scenario==='coralChoir'&&s.practiceStats&&s.towers.some(t=>pearlSource(s,t)&&s.enemies.some(e=>sirenActive(e)&&dist(xy(t.cell),point(s,e))<=SIREN_RADIUS)))s.practiceStats.pearlProtectedTime+=dt;
 for(const t of s.towers){if(t.aikoRange>0)t.aikoRange=Math.max(0,t.aikoRange-dt);aimAttack(s,t,dt);}stepHero(s,dt);
 const reflections=[];
 for(const e of s.enemies){
  if(e.hp<=0)continue;if(e.stormMark>0)e.stormMark=Math.max(0,e.stormMark-dt);if(e.dragonEmber>0)e.dragonEmber=Math.max(0,e.dragonEmber-dt);e.flash=Math.max(0,(e.flash||0)-dt);
  const burning=e.burn>0;
  if(burning){
   if(!(e.type==='cinder'&&e.shield>0)){
    const before=e.hp;
    hurt(s,e,e.burnDps*Math.min(dt,e.burn)*(activePathTerrain(s,e.progress)?.burnMultiplier||1),.8,true);
    if(s.scenario==='cinderForge'&&s.practiceStats&&e.type==='cinder'&&!e.cinderBurned&&e.hp<before){e.cinderBurned=true;s.practiceStats.cinderBurns++;}
   }
   e.burn-=dt;if(e.burn<=0)e.burnDps=0;
  }
  if(e.type==='purifier'&&e.hp>0){
   e.purifierPulse=Math.max(0,(e.purifierPulse||0)-dt);
   if(!(e.freeze>0)&&!(e.sealMuted>0)){
    e.purifierCooldown=(e.purifierCooldown??2.8)-dt;
    if(e.purifierCooldown<=0){e.purifierCooldown=2.8;const pos=point(s,e);let changed=0;
     for(const ally of s.enemies)if(ally!==e&&ally.hp>0&&!isBoss(ally.type)&&(ally.burn>0||ally.slow>0)&&dist(pos,point(s,ally))<=1.5){ally.burn=0;ally.burnDps=0;ally.slow=0;changed++;}
     if(changed){e.purifierPulse=.6;s.notice='Dawn Purifier removed burn and slow from nearby escorts.';effect(s,{to:pos,kind:'wardMuted',color:'#a9e5d9',ttl:.5,radius:1.5});}
    }
   }
  }
  if(e.type==='stalker'&&e.hp>0){
   if(e.phaseVeil>0)e.phaseVeil=Math.max(0,e.phaseVeil-dt);
   else if(!e.phaseUsed&&e.hp<=e.maxHp*.55){e.phaseUsed=true;e.phaseVeil=1.4;s.notice='Phase Stalker veiled! Hero and area damage still hit.';effect(s,{to:point(s,e),kind:'wardMuted',color:'#c6adff',ttl:.45,radius:1.2});}
  }
  if(e.type==='scarab'){e.shellDelay=Math.max(0,(e.shellDelay||0)-dt);if(shellRecharging(e))e.shield=Math.min(e.maxShield,e.shield+e.maxShield*.25*dt);}
  if(MAPS[s.map].theme==='forest'&&e.hp>0&&!(MAPS[s.map].burnStopsRegen&&burning))e.hp=Math.min(e.maxHp,e.hp+e.maxHp*.009*dt);
  if(e.type==='glassmender'){
   e.glassPulse=Math.max(0,(e.glassPulse||0)-dt);
   if(!(e.freeze>0)&&!(e.sealMuted>0)){
    e.glassCooldown=(e.glassCooldown??2.4)-dt;
    if(e.glassCooldown<=0){e.glassCooldown=2.4;const pos=point(s,e);let healed=0;
     for(const ally of s.enemies)if(ally!==e&&ally.hp>0&&!isBoss(ally.type)&&ally.maxShield>0&&(ally.shield||0)<ally.maxShield&&dist(pos,point(s,ally))<=1.6){
      if(repairBlocked(ally)){if(s.scenario==='glassworks'&&s.practiceStats&&!ally.glassBlockedCounted){ally.glassBlockedCounted=true;s.practiceStats.glassRepairsBlocked++;}continue;}
      ally.shield=Math.min(ally.maxShield,(ally.shield||0)+Math.max(1,Math.round(ally.maxShield*.2)));healed++;
     }
     if(healed){e.glassPulse=.5;effect(s,{to:pos,kind:'heal',color:'#a9e4bc',ttl:.45,radius:1.6});s.notice='Glass Mender repaired nearby shields! Freeze or silence the Mender.';}
    }
   }
  }
  if(e.type==='devourer'){
   e.devourerPulse=Math.max(0,(e.devourerPulse||0)-dt);
   if(!(e.freeze>0)&&!(e.sealMuted>0)){
    e.devourerCooldown=(e.devourerCooldown??3)-dt;
    if(e.devourerCooldown<=0){e.devourerCooldown=3;const pos=point(s,e);let removed=0;
     for(const tower of s.towers)if(tower.aikoRange>0&&dist(pos,xy(tower.cell))<=1.7){tower.aikoRange=0;removed++;}
     if(removed){e.devourerPulse=.65;effect(s,{to:pos,kind:'wardMuted',color:'#edb6ef',ttl:.6,radius:1.7});s.notice='Lantern Devourer consumed nearby Beacon Weave range bonuses! Freeze or silence its pulse.';}
    }
   }
  }
  if(e.type==='nullscribe'){
   e.nullPulse=Math.max(0,(e.nullPulse||0)-dt);
   if(!(e.freeze>0)&&!(e.sealMuted>0)){
    e.nullCooldown=(e.nullCooldown??2.2)-dt;
    if(e.nullCooldown<=0){e.nullCooldown=2.2;const pos=point(s,e);let removed=0;
     for(const ally of s.enemies)if(ally!==e&&ally.hp>0&&!isBoss(ally.type)&&dist(pos,point(s,ally))<=1.6&&(ally.stormMark>0||ally.harpTime>0||ally.scribeTime>0||ally.etcherTime>0)){ally.stormMark=0;ally.harpTime=0;ally.scribeTime=0;ally.etcherTime=0;removed++;}
     if(removed){e.nullPulse=.5;effect(s,{to:pos,kind:'wardMuted',color:'#b7c7f7',ttl:.45,radius:1.6});s.notice='Null Scribe cleansed allied damage marks! Freeze it to stop the pulse.';}
    }
   }
  }
  if(e.type==='healer'){e.healCd=(e.healCd||0)-dt;if(e.healCd<=0){e.healCd=2.3;for(const a of s.enemies){if(a!==e&&a.hp>0&&dist(point(s,e),point(s,a))<1.45)a.hp=Math.min(a.maxHp,a.hp+Math.round(a.maxHp*.08));}effect(s,{to:point(s,e),kind:'heal',color:'#abf4a4',ttl:.4,radius:1.45});}}
  if(e.type==='empress'&&e.hp>0&&e.hp<=e.maxHp*.6&&!e.mirrorAwakened){
   e.mirrorAwakened=true;
   for(const offset of [.18,.43]){
    const mirror=makeEnemy(s,'reflection',Math.min(s.path.length-1-.01,e.progress+offset));
    reflections.push({...mirror,ownerId:e.id});
   }
   s.notice='Mirror Empress summoned two Reflections. Switch to First or attack the group!';
   effect(s,{to:point(s,e),kind:'heroSkill',color:'#aaf5ff',ttl:.65,radius:1.5});
  }
  if(e.type==='sovereign'&&e.hp>0){
   e.jadeRecover=Math.max(0,(e.jadeRecover||0)-dt);
   if(e.jadeCharge>0){
    if(e.jadeDamage>=e.maxHp*.08){
     e.jadeCharge=0;e.jadeRecover=1.2;e.jadeBroken=true;if(s.scenario==='sovereignTrial'&&s.practiceStats)s.practiceStats.jadeRituals++;
     s.notice='Jade ritual broken! The Sovereign cannot restore health.';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#fff1bc',ttl:.5,radius:1.4});
    }else{
     e.jadeCharge=Math.max(0,e.jadeCharge-dt);
     if(!e.jadeCharge){e.hp=Math.min(e.maxHp,e.hp+e.maxHp*.12);e.jadeRecover=1.2;e.jadeBroken=false;s.notice='Jade ritual completed! The Sovereign restored health.';effect(s,{to:point(s,e),kind:'heal',color:'#d7ed9d',ttl:.5,radius:1.5});}
    }
   }else if(!e.jadeRecover&&(e.jadeStage||0)<2&&e.hp<=e.maxHp*((e.jadeStage||0)===0?.68:.32)){
    e.jadeStage=(e.jadeStage||0)+1;e.jadeCharge=2.6;e.jadeDamage=0;e.jadeBroken=false;
    s.notice='Jade healing ritual! Deal 8% of maximum health before it finishes.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#d7ed9d',ttl:.7,radius:1.5});
   }
  }
  if(e.type==='prismoracle'&&e.hp>0){
   e.oracleRecover=Math.max(0,(e.oracleRecover||0)-dt);
   if(e.oracleCharge>0){
    if((e.oracleRoles||[]).length>=3){
     e.oracleCharge=0;e.oracleRecover=1.2;e.oracleBroken=true;if(s.scenario==='oracleTrial'&&s.practiceStats)s.practiceStats.oracleRites++;
     s.notice='Threefold Rite broken by damage, control and support guardians!';
     effect(s,{to:point(s,e),kind:'wardMuted',color:'#e5b8f3',ttl:.65,radius:1.6});
    }else{
     e.oracleCharge=Math.max(0,e.oracleCharge-dt);
     if(!e.oracleCharge){e.oracleRecover=1.2;e.oracleBroken=false;e.shield=Math.max(e.shield||0,280);e.maxShield=Math.max(e.maxShield||0,280);s.notice='Threefold Rite completed! Prism Oracle gained a 280-point shield.';effect(s,{to:point(s,e),kind:'heal',color:'#e5b8f3',ttl:.6,radius:1.6});}
    }
   }else if(!e.oracleRecover&&(e.oracleStage||0)<2&&e.hp<=e.maxHp*((e.oracleStage||0)===0?.65:.30)){
    e.oracleStage=(e.oracleStage||0)+1;e.oracleCharge=3.6;e.oracleRoles=[];e.oracleBroken=false;
    s.notice='Threefold Rite! Hit the Oracle with one damage, one control and one support guardian.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#e5b8f3',ttl:.75,radius:1.6});
   }
  }
  if(e.type==='sphinx'&&e.hp>0){
   e.sphinxRecover=Math.max(0,(e.sphinxRecover||0)-dt);
   if(e.sphinxCharge>0){
    e.sphinxCharge=Math.max(0,e.sphinxCharge-dt);
    if(!e.sphinxCharge){e.sphinxRecover=1.2;e.sphinxBroken=false;for(let j=0;j<2;j++)reflections.push(makeEnemy(s,'opal',Math.max(0,e.progress-j*.7)));s.notice='Opal riddle complete! Two Opal Mantas summoned.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#cbbbf8',ttl:.7,radius:1.7});}
   }else if(!e.sphinxStage&&e.hp<=e.maxHp*.55){
    e.sphinxStage=1;e.sphinxCharge=5;e.sphinxBroken=false;s.notice='Opal riddle charging! Hit with a hero skill while the Moon Etcher mark is active.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#cbbbf8',ttl:.7,radius:1.7});
   }
  }
  if(e.type==='reefking'&&e.hp>0){
   e.reefRecover=Math.max(0,(e.reefRecover||0)-dt);
   if(e.reefCharge>0){
    if((e.reefSources||[]).length>=2){e.reefCharge=0;e.reefRecover=1.2;e.reefBroken=true;if(s.scenario==='reefTrial'&&s.practiceStats)s.practiceStats.reefChoruses++;s.notice='Pearl chorus interrupted! Two protected guardians struck the Reef King.';effect(s,{to:point(s,e),kind:'wardMuted',color:'#fff0f7',ttl:.6,radius:1.5});}
    else{e.reefCharge=Math.max(0,e.reefCharge-dt);if(!e.reefCharge){e.reefRecover=1.2;e.reefBroken=false;e.shield=(e.shield||0)+Math.round(e.maxHp*.16);e.maxShield=Math.max(e.maxShield||0,e.shield);s.notice='Pearl chorus complete! Reef King regained a 16% max-health shield.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#ffb9d6',ttl:.6,radius:1.6});}}
   }else if(!e.reefRecover&&(e.reefStage||0)<2&&e.hp<=e.maxHp*((e.reefStage||0)===0?.65:.3)){
    e.reefStage=(e.reefStage||0)+1;e.reefCharge=4;e.reefSources=[];e.reefBroken=false;s.notice='Pearl chorus charging! Hit with two different Pearl-protected guardians.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#ffb9d6',ttl:.7,radius:1.6});
   }
  }
  if(e.type==='leviathan'&&e.hp>0){
   e.abyssRecover=Math.max(0,(e.abyssRecover||0)-dt);
   if(e.abyssCharge>0){
    const escaped=s.hero&&dist(xy(s.hero.cell),point(s,e))>2.6;
    e.abyssEscape=escaped?(e.abyssEscape||0)+dt:0;
    if(e.abyssEscape>=.8-1e-8){
     e.abyssCharge=0;e.abyssRecover=1.2;e.abyssBroken=true;
     if(s.scenario==='abyssTrial'&&s.practiceStats)s.practiceStats.abyssGraspsStopped=(s.practiceStats.abyssGraspsStopped||0)+1;
     s.notice='Tidal grasp evaded! The hero can move freely.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#aaf6ff',ttl:.55,radius:2.6});
    }else{
     e.abyssCharge=Math.max(0,e.abyssCharge-dt);
     if(!e.abyssCharge){e.abyssRecover=1.2;e.abyssBroken=false;if(s.hero){s.hero.moveCd=Math.max(s.hero.moveCd||0,3.5);s.hero.graspLock=Math.max(s.hero.graspLock||0,3.5);}s.notice='Tidal grasp landed! Hero movement locked for 3.5 seconds; attacks and skills still work.';effect(s,{to:s.hero?xy(s.hero.cell):point(s,e),kind:'wardMuted',color:'#7fe3e4',ttl:.7,radius:.85});}
    }
   }else if(!e.abyssRecover&&(e.abyssStage||0)<2&&e.hp<=e.maxHp*((e.abyssStage||0)===0?.65:.3)){
    e.abyssStage=(e.abyssStage||0)+1;e.abyssCharge=4;e.abyssEscape=0;e.abyssBroken=false;
    s.notice='Tidal grasp charging! Keep the hero outside 2.6 tiles for 0.8 seconds.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#7fe3e4',ttl:.65,radius:2.6});
   }
  }
  if(e.type==='briarqueen'&&e.hp>0){
   e.briarRecover=Math.max(0,(e.briarRecover||0)-dt);
   if(e.briarCharge>0){
    const link=s.enemies.find(a=>a.id===e.briarLinkId&&a.type==='briar'&&a.briarOwner===e.id);
    if(link&&(link.freeze>0||link.sealMuted>0)){
     e.briarCharge=0;e.briarRecover=1.2;e.briarBroken=true;if(s.scenario==='briarTrial'&&s.practiceStats)s.practiceStats.briarCrownStopped++;
     s.notice='Briar crown interrupted! The linked Herald was frozen or silenced.';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#e6ffc7',ttl:.5,radius:1.8});
    }else{
     e.briarCharge=Math.max(0,e.briarCharge-dt);
     if(!e.briarCharge){e.briarRecover=1.2;e.briarBroken=false;const cap=Math.round(e.maxHp*.18);e.shield=Math.max(e.shield||0,cap);e.maxShield=Math.max(e.maxShield||0,e.shield);s.notice='Briar crown completed! The Queen gained a shield.';effect(s,{to:point(s,e),kind:'heal',color:'#d2ec9b',ttl:.65,radius:1.7});}
    }
   }else if(!e.briarRecover&&(e.briarStage||0)<2&&e.hp<=e.maxHp*((e.briarStage||0)===0?.65:.3)){
    e.briarStage=(e.briarStage||0)+1;e.briarCharge=4.5;e.briarBroken=false;
    const link=makeEnemy(s,'briar',Math.min(s.path.length-1-.01,e.progress+.35));link.briarOwner=e.id;e.briarLinkId=link.id;reflections.push(link);
    s.notice='Briar crown charging! Freeze or silence the linked Herald.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#d2ec9b',ttl:.65,radius:2.4});
   }
  }
  if(e.type==='lunar'&&e.hp>0){
   e.lunarRecover=Math.max(0,(e.lunarRecover||0)-dt);
   if(e.lunarVeil>0)e.lunarVeil=Math.max(0,e.lunarVeil-dt);
   if(e.lunarCharge>0){
    const pos=point(s,e),heroClose=s.hero&&dist(pos,xy(s.hero.cell))<=2.4,beacon=s.towers.some(t=>t.type==='beacon'&&!(t.timeLock>0)&&dist(pos,xy(t.cell))<=TOWERS.beacon.revealRadius);
    if(heroClose&&beacon){e.lunarCharge=0;e.lunarRecover=1.2;e.lunarBroken=true;if(s.scenario==='lunarTrial'&&s.practiceStats)s.practiceStats.lunarShroudsStopped++;s.notice='Lunar shroud broken by hero and Moon Beacon!';effect(s,{to:pos,kind:'heroSkill',color:'#e5efff',ttl:.5,radius:1.8});}
    else{e.lunarCharge=Math.max(0,e.lunarCharge-dt);if(!e.lunarCharge){e.lunarVeil=2.2;e.lunarRecover=2.2;e.lunarBroken=false;s.notice='Lunar shroud! Hero and area damage can still hit.';effect(s,{to:pos,kind:'heroSkill',color:'#cbd7ff',ttl:.65,radius:2.4});}}
   }else if(!e.lunarRecover&&!e.lunarVeil&&(e.lunarStage||0)<2&&e.hp<=e.maxHp*((e.lunarStage||0)===0?.65:.3)){
    e.lunarStage=(e.lunarStage||0)+1;e.lunarCharge=3.2;e.lunarBroken=false;s.notice='Lunar shroud charging! Bring hero within 2.4 tiles and Moon Beacon within 1.8.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#cbd7ff',ttl:.65,radius:2.4});
   }
  }
  if(e.type==='solar'&&e.hp>0){
   e.solarRecover=Math.max(0,(e.solarRecover||0)-dt);
   if(e.solarCharge>0){
    if(burning&&(e.slow>0||e.freeze>0)){e.solarCharge=0;e.solarRecover=1.2;e.solarBroken=true;if(s.scenario==='solarTrial'&&s.practiceStats)s.practiceStats.solarSurgesStopped++;s.notice='Solar surge interrupted by fire and frost!';effect(s,{to:point(s,e),kind:'heroSkill',color:'#fff1c6',ttl:.5,radius:1.8});}
    else{e.solarCharge=Math.max(0,e.solarCharge-dt);if(!e.solarCharge){
     e.solarRecover=1.2;e.solarBroken=false;const pos=point(s,e);let affected=0;
     for(const ally of s.enemies)if(ally.hp>0&&!isBoss(ally.type)&&dist(pos,point(s,ally))<=2.4){ally.solarHaste=Math.max(ally.solarHaste||0,4);affected++;}
     s.notice='Solar surge! '+affected+' escorts gain haste.';effect(s,{to:pos,kind:'heroSkill',color:'#ffd49b',ttl:.65,radius:2.4});
    }}
   }else if(!e.solarRecover&&(e.solarStage||0)<2&&e.hp<=e.maxHp*((e.solarStage||0)===0?.65:.30)){
    e.solarStage=(e.solarStage||0)+1;e.solarCharge=3.6;e.solarBroken=false;s.notice='Solar surge charging! Burn and slow or freeze the Colossus together.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#ffd49b',ttl:.65,radius:2.4});
   }
  }
  if(e.type==='glassharbinger'&&e.hp>0){
   e.glassRecover=Math.max(0,(e.glassRecover||0)-dt);
   if(e.glassCharge>0){const links=glassLinks(s,e);
    if(!links.length){e.glassCharge=0;e.glassRecover=1.2;e.glassBroken=true;if(s.scenario==='prismforgeTrial'&&s.practiceStats&&e.glassLinks?.length)s.practiceStats.glassRituals++;s.notice='Glass ritual interrupted! No linked shield remains.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#fff1db',ttl:.5,radius:1.8});}
    else{e.glassCharge=Math.max(0,e.glassCharge-dt);if(!e.glassCharge){
     e.glassRecover=1.2;e.glassBroken=false;let left=Math.max(0,Math.round(e.maxHp*.15)-(e.shield||0)),total=0;
     for(const ally of links){const drained=Math.min(left,Math.floor(ally.shield*.5));ally.shield-=drained;left-=drained;total+=drained;}
     e.shield=(e.shield||0)+total;e.maxShield=Math.max(e.maxShield||0,e.shield);s.notice='Glass ritual complete! '+total+' shield transferred from escorts.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#e4a8eb',ttl:.65,radius:2.5});
    }}
   }else if(!e.glassRecover&&(e.glassStage||0)<2&&e.hp<=e.maxHp*((e.glassStage||0)===0?.65:.30)){
    e.glassStage=(e.glassStage||0)+1;const pos=point(s,e);
    e.glassLinks=s.enemies.filter(a=>a!==e&&a.hp>0&&a.shield>0&&!isBoss(a.type)&&dist(pos,point(s,a))<=2.5).sort((a,b)=>dist(pos,point(s,a))-dist(pos,point(s,b))||a.id-b.id).slice(0,3).map(a=>a.id);
    e.glassCharge=3.2;e.glassBroken=false;s.notice='Glass ritual charging! Break the linked escorts’ shields.';effect(s,{to:pos,kind:'heroSkill',color:'#e4a8eb',ttl:.65,radius:2.5});
   }
  }
  if(e.type==='rimedragon'&&e.hp>0){
   e.dragonRecover=Math.max(0,(e.dragonRecover||0)-dt);
   if(e.dragonCharge>0){
    if(burning){e.dragonCharge=0;e.dragonRecover=1.2;e.dragonBroken=true;if(s.scenario==='emberglassTrial'&&s.practiceStats)s.practiceStats.rimeBreathsBroken++;s.notice='Rime breath interrupted by fire!';effect(s,{to:point(s,e),kind:'heroSkill',color:'#ffbd8c',ttl:.5,radius:1.8});}
    else{e.dragonCharge=Math.max(0,e.dragonCharge-dt);if(!e.dragonCharge){
     e.dragonRecover=1.2;e.dragonBroken=false;const pos=point(s,e);
     for(const ally of s.enemies)if(ally!==e&&ally.hp>0&&!isBoss(ally.type)&&dist(pos,point(s,ally))<=2.2&&!(ally.burn>0))ally.dragonFrost=4;
     s.notice='Rime breath released! Nearby escorts have frost armor; burn them to expose them.';effect(s,{to:pos,kind:'heroSkill',color:'#b9deff',ttl:.65,radius:2.2});
    }}
   }else if(!e.dragonRecover&&(e.dragonStage||0)<2&&e.hp<=e.maxHp*((e.dragonStage||0)===0?.65:.30)){
    e.dragonStage=(e.dragonStage||0)+1;e.dragonCharge=3;e.dragonBroken=false;s.notice='Rime breath charging! Ignite the Dragon to interrupt it.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#b9deff',ttl:.65,radius:2.2});
   }
  }
  if(e.type==='monarch'&&e.hp>0){
   e.crystalRecover=Math.max(0,(e.crystalRecover||0)-dt);
   if(e.crystalCharge>0){
    if(!(e.shield>0)){
     e.crystalCharge=0;e.crystalRecover=1.2;e.crystalBroken=true;if(s.scenario==='frostspireTrial'&&s.practiceStats)s.practiceStats.crystalWardsBroken++;
     s.notice='Crystal ward shattered! The Lattice escort was prevented.';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#ddfff4',ttl:.5,radius:1.6});
    }else{
     e.crystalCharge=Math.max(0,e.crystalCharge-dt);
     if(!e.crystalCharge){
      e.shield=0;e.crystalRecover=1.2;e.crystalBroken=false;
      for(const offset of [.3,.7])reflections.push(makeEnemy(s,'lattice',Math.max(0,e.progress-offset)));
      s.notice='Crystal ward released! Two Lattice Sentinels joined the wave.';
      effect(s,{to:point(s,e),kind:'heroSkill',color:'#a9fff1',ttl:.65,radius:1.6});
     }
    }
   }else if(!e.crystalRecover&&(e.crystalStage||0)<2&&e.hp<=e.maxHp*((e.crystalStage||0)===0?.65:.30)){
    e.crystalStage=(e.crystalStage||0)+1;e.crystalCharge=3.4;e.crystalBroken=false;
    e.shield=Math.round(e.maxHp*.12);e.maxShield=e.shield;
    s.notice='Crystal ward charging! Break its shield before the escort arrives.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#a9fff1',ttl:.65,radius:1.6});
   }
  }
  if(e.type==='archivist'&&e.hp>0){
   e.studyRecover=Math.max(0,(e.studyRecover||0)-dt);
   if(e.studyCharge>0){
    if((e.studyHits||0)>=2){e.studyCharge=0;e.studyRecover=1.2;e.studyBroken=true;if(s.scenario==='archiveTrial'&&s.practiceStats)s.practiceStats.archiveSealsBroken++;s.notice='Archive seal broken by two normal hero attacks!';effect(s,{to:point(s,e),kind:'heroSkill',color:'#f3edff',ttl:.5,radius:1.7});}
    else{e.studyCharge=Math.max(0,e.studyCharge-dt);if(!e.studyCharge){if(s.hero)s.hero.sealTime=Math.max(s.hero.sealTime||0,4);e.studyRecover=1.2;e.studyBroken=false;s.notice='Archive seal released! Hero skill recovery is halted for four seconds.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#cfd4ff',ttl:.65,radius:1.7});}}
   }else if(!e.studyRecover&&(e.studyStage||0)<2&&e.hp<=e.maxHp*((e.studyStage||0)===0?.65:.30)){
    e.studyStage=(e.studyStage||0)+1;e.studyCharge=3.2;e.studyHits=0;e.studyBroken=false;s.notice='Archive seal charging! Land two normal hero attacks.';effect(s,{to:point(s,e),kind:'heroSkill',color:'#cfd4ff',ttl:.65,radius:1.7});
   }
  }
  if(e.type==='chronarch'&&e.hp>0){
   e.timeRecover=Math.max(0,(e.timeRecover||0)-dt);
   if(e.timeCharge>0){
    if((e.timeSources||[]).length>=3){
     e.timeCharge=0;e.timeRecover=1.2;e.timeBroken=true;if(s.scenario==='clockworkTrial'&&s.practiceStats)s.practiceStats.timeLocksBroken++;s.notice='Time lock interrupted by three different guardians!';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#fff5cd',ttl:.5,radius:CHRONO_RADIUS});
    }else{
     e.timeCharge=Math.max(0,e.timeCharge-dt);
     if(!e.timeCharge){const pos=point(s,e);for(const t of s.towers)if(dist(pos,xy(t.cell))<=CHRONO_RADIUS)t.timeLock=Math.max(t.timeLock||0,CHRONO_LOCK_TIME);
      e.timeRecover=1.2;e.timeBroken=false;s.notice='Time lock released! Nearby guardians cannot attack for 2.2 seconds.';effect(s,{to:pos,kind:'heroSkill',color:'#ffd191',ttl:.7,radius:CHRONO_RADIUS});}
    }
   }else if(!e.timeRecover&&(e.timeStage||0)<2&&e.hp<=e.maxHp*((e.timeStage||0)===0?.65:.30)){
    e.timeStage=(e.timeStage||0)+1;e.timeCharge=2.8;e.timeSources=[];e.timeBroken=false;s.notice='Time lock charging! Hit with three different guardians.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#ffd191',ttl:.7,radius:CHRONO_RADIUS});
   }
  }
  if(e.type==='matriarch'&&e.hp>0){
   e.astralRecover=Math.max(0,(e.astralRecover||0)-dt);
   if(e.astralCharge>0){
    if(s.hero&&dist(xy(s.hero.cell),point(s,e))<=MOTH_VEIL_RADIUS){
     e.astralCharge=0;e.astralRecover=1.2;e.astralBlocked=true;if(s.scenario==='astralTrial'&&s.practiceStats)s.practiceStats.constellationsBroken++;
     s.notice='Constellation broken! Your hero dispersed the summons.';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#f5e2ff',ttl:.5,radius:MOTH_VEIL_RADIUS});
    }else{
     e.astralCharge=Math.max(0,e.astralCharge-dt);
     if(!e.astralCharge){
      for(const offset of [.28,.65])reflections.push(makeEnemy(s,'moth',Math.max(0,e.progress-offset)));
      e.astralRecover=1.2;e.astralBlocked=false;s.notice='Astral Matriarch summoned two moths! Move your hero toward the next constellation.';
      effect(s,{to:point(s,e),kind:'heroSkill',color:'#d9b7ff',ttl:.65,radius:MOTH_VEIL_RADIUS});
     }
    }
   }else if(!e.astralRecover&&(e.astralStage||0)<2&&e.hp<=e.maxHp*((e.astralStage||0)===0?.65:.30)){
    e.astralStage=(e.astralStage||0)+1;e.astralCharge=2.6;e.astralBlocked=false;
    s.notice='Constellation charging! Move your hero within 2.4 tiles.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#d9b7ff',ttl:.65,radius:MOTH_VEIL_RADIUS});
   }
  }
  if(e.type==='regent'&&e.hp>0){
   e.mistRecover=Math.max(0,(e.mistRecover||0)-dt);
   if(e.mistCharge>0){
    if(e.slow>0||e.freeze>0){
     e.mistCharge=0;e.mistRecover=1.2;e.mistBlocked=true;if(s.scenario==='mistTrial'&&s.practiceStats)s.practiceStats.veilsBroken++;
     s.notice='Mist veil dispersed! The escort stays unshielded.';
     effect(s,{to:point(s,e),kind:'heroSkill',color:'#b9e1ed',ttl:.5,radius:2.25});
    }else{
     e.mistCharge=Math.max(0,e.mistCharge-dt);
     if(!e.mistCharge){
      const pos=point(s,e);for(const a of s.enemies)if(a!==e&&a.hp>0&&!isBoss(a.type)&&dist(pos,point(s,a))<=2.25){
       const shield=Math.round(a.maxHp*.2);a.shield=Math.max(a.shield||0,shield);a.maxShield=Math.max(a.maxShield||0,a.shield);
      }
      e.mistRecover=1.2;e.mistBlocked=false;s.notice='Mist veil released! Nearby escorts gain a shield.';
      effect(s,{to:pos,kind:'heroSkill',color:'#b9e1ed',ttl:.65,radius:2.25});
     }
    }
   }else if(!e.mistRecover&&(e.mistStage||0)<2&&e.hp<=e.maxHp*((e.mistStage||0)===0?.65:.3)){
    e.mistStage=(e.mistStage||0)+1;e.mistCharge=2;e.mistBlocked=false;
    s.notice='Mist veil charging! Slow or freeze the Regent to interrupt.';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#b9e1ed',ttl:.65,radius:2.25});
   }
  }
  if(e.type==='tempest'&&e.hp>0){
   const stage=e.tempestStage||0;
   e.tempestRecover=Math.max(0,(e.tempestRecover||0)-dt);
   if((e.tempestCharge>0||e.tempestDash>0)&&(e.slow>0||e.freeze>0)){
    e.tempestCharge=0;e.tempestDash=0;e.tempestRecover=1.1;
    if(s.practiceStats&&s.scenario==='tempestTrial')s.practiceStats.tempestGrounded++;
    s.notice='Tempest King grounded! Frost stopped the charge.';
   }else if(e.tempestCharge>0){
    e.tempestCharge=Math.max(0,e.tempestCharge-dt);
    if(!e.tempestCharge){e.tempestDash=1.8;s.notice='Tempest King dashing! Slow or freeze him!';}
   }else if(e.tempestDash>0){e.tempestDash=Math.max(0,e.tempestDash-dt);if(!e.tempestDash)e.tempestRecover=.8;}
   else if(!e.tempestRecover&&stage<2&&e.hp<=e.maxHp*(stage===0?.65:.30)){
    e.tempestStage=stage+1;e.tempestCharge=1.2;s.notice='Tempest King charging! Slow or freeze him!';
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#a2f5d0',ttl:.7,radius:1.4});
   }
  }
  if(e.type==='boss'&&e.hp<e.maxHp*.5&&!e.phase&&e.hp>0){e.phase=1;e.shield=(e.shield||0)+Math.round(e.maxHp*.12);e.maxShield=Math.max(e.shield,e.maxShield||0);effect(s,{to:point(s,e),kind:'heroSkill',color:'#ff547c',ttl:.7,radius:1.4});s.notice='Void Lord enraged! Shield restored.';}
  if(e.type==='boss'&&e.eclipseCharge>0&&e.hp>0){
   e.eclipseCharge=Math.max(0,e.eclipseCharge-dt);
   if(!e.eclipseCharge){
    e.shield+=Math.round(e.maxHp*.1);e.maxShield=Math.max(e.maxShield,e.shield);
    effect(s,{to:point(s,e),kind:'heroSkill',color:'#e6caff',ttl:.7,radius:1.6});
    s.notice='Eclipse Ward restored the Void Lord’s shield.';
   }
  }
  if(e.type==='boss'&&e.phase===1&&e.hp>0&&e.hp<e.maxHp*.22){e.eclipseCharge=3;e.phase=2;e.shield+=Math.round(e.maxHp*.08);e.maxShield=Math.max(e.maxShield,e.shield);effect(s,{to:point(s,e),kind:'heroSkill',color:'#d6a0ff',ttl:.7,radius:2});s.notice='Eclipse Ward charging. Hit the Void Lord with a hero skill to interrupt!';}
 }
 // Apply each defeated courier's pulse before movement, independent of enemy array order.
 // Slowing or freezing the carrier on the killing blow prevents its pulse.
 for(const e of s.enemies)if(e.type==='courier'&&e.hp<=0&&!(e.slow>0)&&!(e.freeze>0)){
  const pos=point(s,e);let boosted=false;
  for(const ally of s.enemies)if(ally.hp>0&&!isBoss(ally.type)&&ally.type!=='courier'&&dist(pos,point(s,ally))<=COURIER_RADIUS){
   ally.courierHaste=Math.max(COURIER_DURATION,ally.courierHaste||0);boosted=true;
  }
  if(boosted){effect(s,{to:pos,kind:'courierPulse',color:'#8cf1e7',ttl:.5,radius:COURIER_RADIUS});s.notice='Mist Courier released a haste pulse! Slow it before defeating it.';}
 }
 // Briar's one-time death gift creates a 40-point shield only for unshielded ordinary escorts.
 // Existing shield capacity, bosses, summons and other Heralds are never changed.
 for(const e of s.enemies)if(e.type==='briar'&&e.hp<=0&&!(e.freeze>0)&&!(e.sealMuted>0)){
  const pos=point(s,e);const allies=s.enemies.filter(a=>a.hp>0&&!isBoss(a.type)&&!['briar','splinter','reflection'].includes(a.type)&&!(a.maxShield>0)&&!(a.shield>0)&&dist(pos,point(s,a))<=1.5).sort((a,b)=>b.progress-a.progress||a.id-b.id).slice(0,3);
  for(const ally of allies){ally.shield=40;ally.maxShield=40;}
  if(allies.length){effect(s,{to:pos,kind:'heal',color:'#c7e39b',ttl:.6,radius:1.5});s.notice='Briar Herald shielded nearby escorts! Freeze or silence before defeating it.';}
 }
 const surviving=reflections;
 for(const e of s.enemies){
  if(e.hp<=0){
   // The two splinters enter behind the impact point and are not processed until the next tick.
   if(e.type==='husk'&&!e.charred&&!(e.burn>0)){
    surviving.push(makeEnemy(s,'splinter',e.progress),makeEnemy(s,'splinter',Math.max(0,e.progress-.32)));
   }
   s.kills++;if(s.practiceStats){if(s.scenario==='briarGrove'&&e.type==='briar'&&(e.freeze>0||e.sealMuted>0))s.practiceStats.briarStopped++;if(e.type==='shield')s.practiceStats.sentinels++;if(e.type==='healer')s.practiceStats.shamans++;if(e.type==='empress')s.practiceStats.empresses++;if(e.type==='tempest')s.practiceStats.tempestDefeated++;if(e.type==='scarab')s.practiceStats.scarabs++;if(e.type==='sovereign')s.practiceStats.sovereigns++;if(e.type==='binder')s.practiceStats.binders++;if(e.type==='regent')s.practiceStats.regents++;if(e.type==='cinder')s.practiceStats.cinders++;if(e.type==='matriarch')s.practiceStats.matriarchs++;if(e.type==='chronarch')s.practiceStats.chronarchs++;if(e.type==='archivist')s.practiceStats.archivists++;if(e.type==='monarch')s.practiceStats.monarchs++;if(e.type==='rimedragon')s.practiceStats.rimeDragons++;if(e.type==='glassharbinger')s.practiceStats.glassHarbingers++;if(e.type==='solar')s.practiceStats.solarBosses++;if(e.type==='lunar')s.practiceStats.lunarBosses++;if(e.type==='briarqueen')s.practiceStats.briarQueenDefeated++;if(e.type==='leviathan')s.practiceStats.leviathanDefeated++;if(e.type==='reefking')s.practiceStats.reefKingDefeated++;if(e.type==='sphinx')s.practiceStats.sphinxDefeated++;if(e.type==='prismoracle')s.practiceStats.oracleDefeated++;if(e.type==='leech')s.practiceStats.leeches++;if(e.type==='hound')s.practiceStats.windHounds++;if(e.type==='anchor')s.practiceStats.anchors++;if(e.type==='hourglass')s.practiceStats.hourglasses++;if(e.type==='nullscribe')s.practiceStats.nullScribes++;if(e.type==='courier'){s.practiceStats.couriers++;if(e.slow>0||e.freeze>0)s.practiceStats.quietCouriers++;}}const bounty=Math.round(ENEMIES[e.type].bounty*(1+.18*countRelic(s,'bounty')));s.gold+=bounty;if(s.waveStart)s.waveStart.bounty+=bounty;if(s.hero&&!['splinter','reflection'].includes(e.type)){s.hero.xp+=isBoss(e.type)?40:4;s.hero.level=Math.min(5,1+Math.floor(s.hero.xp/100));}defeatEffect(s,e);continue;}
  if(e.type==='thorncharger'){
   const stopThorn=()=>{e.thornDash=0;if(s.scenario==='thornRun'&&s.practiceStats&&!e.thornCounted){e.thornCounted=true;s.practiceStats.thornStopped++;}};
   if(!e.thornSpent&&e.shield===0){e.thornSpent=true;if(e.slow>0||e.freeze>0)stopThorn();else{e.thornDash=2;s.notice='Thorn Charger broke its shell and is sprinting! Slow or freeze to stop it.';effect(s,{to:point(s,e),kind:'galePush',color:'#b9e79a',ttl:.4,radius:.8});}}
   else if(e.thornDash>0){if(e.slow>0||e.freeze>0)stopThorn();else if(e.shield>0)e.thornDash=0;else e.thornDash=Math.max(0,e.thornDash-dt);}
  }
  if(e.type==='hourglass'){
   const stopDash=()=>{e.hourDash=0;if(s.scenario==='hourglassRun'&&s.practiceStats&&!e.hourCounted){e.hourCounted=true;s.practiceStats.hourStopped++;}};
   if(e.hourDash>0){if(e.slow>0||e.freeze>0)stopDash();else e.hourDash=Math.max(0,e.hourDash-dt);}
   else{e.hourCycle=(e.hourCycle||0)+dt;if(e.hourCycle>=4-1e-8){e.hourCycle=0;if(e.slow>0||e.freeze>0)stopDash();else e.hourDash=1.1;}}
  }
  const terrain=activePathTerrain(s,e.progress),b=ENEMIES[e.type],resist=Math.max(b.slowResist||0,(MAPS[s.map].theme==='ice'&&!terrain?.ignoreIceResistance)? .45:0),slow=e.slow>0?(.58+resist*.42):1;
  e.progress+=b.speed*DIFFICULTIES[s.difficulty].speed*modifier(s.wave,s.totalWaves).speed*(e.phase===2?1.5:e.phase===1?1.3:1)*slow*(terrain?.speed||1)*(e.freeze>0?.05:1)*(houndSurging(e)?HOUND_SURGE:1)*(hourglassSurging(e)?1.65:1)*(thornSurging(e)?1.6:1)*Math.max(e.courierHaste>0?COURIER_HASTE:1,e.solarHaste>0?1.45:1)*(e.type==='tempest'&&e.tempestDash>0?3:1)*(e.type==='sovereign'&&e.jadeCharge>0?.55:1)*dt;if(e.courierHaste>0)e.courierHaste=Math.max(0,e.courierHaste-dt);if(e.solarHaste>0)e.solarHaste=Math.max(0,e.solarHaste-dt);e.slow=Math.max(0,(e.slow||0)-dt);e.freeze=Math.max(0,(e.freeze||0)-dt);if(e.freeze===0&&e.frostSigil)e.frostSigil=false;
  if(e.progress>=s.path.length-1){if(s.practiceStats){if(s.wave===1)s.practiceStats.openingLeaks++;if(e.type==='reflection')s.practiceStats.reflectionLeaks++;}s.lives=Math.max(0,s.lives-b.leak-(e.type==='ram'&&e.shield>0?2:0));effect(s,{to:point(s,e),kind:'burst',color:'#ff547c',ttl:.4});}else surviving.push(e);
 }
 s.enemies=surviving;if(s.lives<=0){s.echoes=[];finishWaveReport(s,0);s.phase='lost';s.notice='The shrine has fallen.';return;}
 if(!s.enemies.length&&!s.spawnQueue.length){
  s.echoes=[];
  if(s.wave===s.totalWaves){finishWaveReport(s,0);s.phase='won';s.notice='The realm is safe!';return;}
  for(const t of s.towers){delete t.timeLock;delete t.aikoRange;if(t.type==='moon'){delete t.focusId;delete t.focusHits;}}
  const bonus=40+s.wave*8;s.gold+=bonus;finishWaveReport(s,bonus);s.phase='build';s.effects=s.effects.filter(f=>f.kind==='defeat');s.notice='Wave cleared! +'+bonus+' gold. Prepare your next defense.';
  if(s.wave%3===0&&s.relics.length<5){const keys=Object.keys(RELICS),idx=(s.wave/3-1+s.map)%keys.length;s.relicChoices=[keys[idx],keys[(idx+2)%keys.length],keys[(idx+4)%keys.length]];}
  if(s.hero){s.hero.moveCd=0;delete s.hero.sealTime;delete s.hero.graspLock;}
 }
}
function finishWaveReport(s,bonus){
 const start=s.waveStart;if(!start)return;
 s.waveReport={wave:s.wave,kills:s.kills-start.kills,livesLost:start.lives-s.lives,
  seconds:Math.round(s.elapsed-start.elapsed),bounty:start.bounty,bonus};
 if(s.practiceReports)s.practiceReports.push({...s.waveReport,cleared:s.lives>0});
 s.waveStart=null;
}
// Offspring and boss reflections share the original roster entry instead of expanding the work estimate.
function waveRemaining(s){
 return s.spawnQueue.length+s.enemies.reduce((remaining,e)=>remaining+(e.type==='splinter'?.5:e.type==='reflection'?.25:e.type==='empress'&&e.mirrorAwakened?.5:1),0);
}
function stars(s){return s.phase==='won'?(s.lives>=s.maxLives*.8?3:s.lives>=s.maxLives*.4?2:1):0;}
// A checkpoint is exclusively the preparation state; never serializes an active wave or a victory.
function checkpointData(s){
 if(s.phase!=='build'||s.mode==='practice')return null;
 const {path,pathSet,enemies,spawnQueue,effects,echoes,waveStart,waveReport,...rest}=s;
 return rest;
}
function checkpoint(s){const data=checkpointData(s);return data?JSON.parse(JSON.stringify(data)):null;}
function checkpointJSON(s){
 const data=checkpointData(s);if(!data)return null;
 delete data.notice; // restore always builds its own notice.
 return JSON.stringify(data);
}
function restore(v){
 if(!v||typeof v!=='object'||Array.isArray(v)||v.phase!=='build'||
    (v.mode!==undefined&&!['campaign','survival'].includes(v.mode))||
    !Number.isInteger(v.map)||!MAPS[v.map]||typeof v.difficulty!=='string'||!Object.hasOwn(DIFFICULTIES,v.difficulty))return null;
 const heroType=v.hero?.type;
 if(heroType!==undefined&&(typeof heroType!=='string'||!Object.hasOwn(HEROES,heroType)))return null;
 const s=create(v.map,{difficulty:v.difficulty,hero:heroType,talents:v.talent,mode:v.mode,rank:v.hero?.rank,gear:v.hero?.gear,loot:v.hero?.loot,skills:v.hero?.skills});
 if(!Number.isSafeInteger(v.wave)||v.wave<0||v.wave>=s.totalWaves||!Number.isFinite(v.gold)||v.gold<0||
    !Number.isFinite(v.lives)||v.lives<=0||v.lives>s.maxLives||!Array.isArray(v.towers)||v.towers.length>COLS*ROWS)return null;
 const cells=new Set(),ids=new Set(),branches=['focus','spread'];
 for(const t of v.towers){
  if(!t||typeof t.type!=='string'||!Object.hasOwn(TOWERS,t.type)||!validCell(t.cell)||s.pathSet.has(t.cell)||cells.has(t.cell)||
     !Number.isInteger(t.level)||t.level<1||t.level>5||(!branches.includes(t.spec)&&(t.spec!=null||t.level>3))||
     !Number.isFinite(t.spent)||t.spent<0)return null;
  if(t.id!==undefined){
   if(!Number.isSafeInteger(t.id)||t.id<1||t.id>Number.MAX_SAFE_INTEGER-2*COLS*ROWS||ids.has(t.id))return null;
   ids.add(t.id);
  }
  cells.add(t.cell);
 }
 s.wave=v.wave;s.gold=v.gold;s.lives=v.lives;s.nextId=Math.max(0,...ids)+1;
 s.towers=v.towers.map(t=>({
  id:t.id??s.nextId++,type:t.type,cell:t.cell,level:t.level,cooldown:0,spent:t.spent,
  spec:t.spec??null,target:targetAllowed(t.type,t.target)?t.target:'first',
  ...(Number.isFinite(t.aim?.x)&&Number.isFinite(t.aim?.y)?{aim:{x:t.aim.x,y:t.aim.y}}:{})
 }));
 const nonnegative=n=>typeof n==='number'&&Number.isFinite(n)?Math.max(0,n):0;
 const relicList=(raw,max)=>Array.isArray(raw)?raw.filter(k=>typeof k==='string'&&Object.hasOwn(RELICS,k)).slice(0,max):[];
 s.kills=Math.floor(nonnegative(v.kills));s.elapsed=nonnegative(v.elapsed);
 s.relics=relicList(v.relics,5);s.relicChoices=relicList(v.relicChoices,3);
 s.relicAwarded=Array.isArray(v.relicAwarded)?v.relicAwarded.filter(w=>Number.isSafeInteger(w)&&w>0&&w<=s.wave).slice(0,5):[];
 if(s.hero&&validCell(v.hero?.cell)){
  s.hero.cell=v.hero.cell;s.hero.xp=nonnegative(v.hero.xp);s.hero.level=Math.min(5,1+Math.floor(s.hero.xp/100));
  s.hero.skillCd=Math.min(HEROES[s.hero.type].cooldown,nonnegative(v.hero.skillCd));
 }
 s.notice='Checkpoint restored. Prepare for wave '+(s.wave+1)+'.';return s;
}
const api={COLS,ROWS,CELL,WAVES,TOWERS,TOWER_ROLES,HEROES,ENEMIES,MAPS,PRACTICE_SCENARIOS,PRACTICE_GOALS,practiceObjective,createMirrorTrial,createTempestTrial,createSovereignTrial,createMistTrial,createAstralTrial,createClockworkTrial,createArchiveTrial,createFrostspireTrial,createEmberglassTrial,createPrismforgeTrial,createSolarTrial,createLunarTrial,createBriarTrial,createAbyssTrial,createReefTrial,createSphinxTrial,createOracleTrial,BUILD_TERRAIN,buildTerrainAt,relayActive,heroRelayCountAt,auraSource,warderSource,binderSource,binding,sirenActive,sirenSource,pearlSource,SIREN_RADIUS,SIREN_RANGE_FACTOR,BIND_RADIUS,BIND_INTERVAL,PATH_TERRAIN,pathTerrainAt,DIFFICULTIES,RELICS,TALENTS,create,stats,point,xy,routeCoverage,deploymentPlan,placementSuggestions,guardianLimit,place,upgrade,sell,towerAt,upgradeCost,maxLevel,specialize,TARGET_MODES,setTarget,guardianTargetPreview,supportEnemy,formationBlueprint,validateFormationBlueprint,applyFormationBlueprint,briarLinked,phaseVeiled,lunarVeiled,startWave,step,pathFor,waveQueue,campaignBosses,wavePreview,waveIntel,waveRemaining,wardensInMode,bindersInMode,nullScribesInMode,wardSource,WARD_REDUCTION,houndSurging,opalWarded,HOUND_SURGE,shellRecharging,repairBlocked,mothVeiled,latticeGuarded,rimeGuarded,dragonFrosted,glassLinks,glassLinked,sealMuted,glassPulsing,nullPulsing,devourerPulsing,purifierPulsing,inkVeiled,hourglassCharging,hourglassSurging,thornSurging,CHRONO_RADIUS,CHRONO_LOCK_TIME,scribeMarked,harpMarked,etcherMarked,cogGuarded,anchored,isBoss,bossCharging,mirrorGuards,MIRROR_REDUCTION,relicPreview,chooseRelic,moveHero,abyssSafeTiles,reefChorusTiles,heroSkill,heroCombatStats,heroAttackFactorAt,heroLeechSource,heroWeaverSource,heroRecovery,heroRecoveryAt,leechActive,undertowActive,heroUndertowSource,heroAnchorSource,heroMovementRecovery,heroRankProgress,heroSkillArea,hanaSupportArea,aikoSupportArea,stars,modifier,checkpoint,checkpointJSON,restore};if(typeof module!=='undefined')module.exports=api;else root.TowerDefense=api;
})(globalThis);
