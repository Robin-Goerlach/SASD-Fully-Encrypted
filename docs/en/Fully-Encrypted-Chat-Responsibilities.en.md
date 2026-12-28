# Fully-Encrypted – Responsibilities of the three chats

[Deutsche Fassung](../de/Fully-Encrypted-Chat-Zustaendigkeiten.de.md)

| Chat | Topics it owns | Initialization |
| --- | --- | --- |
| **Strategy** | Product goals, priorities, scope of the next release, platform commitments, budget, and decisions affecting both development tracks. | [Strategy prompt in German](../de/Fully-Encrypted-Initialisierungsprompt-Strategie.de.md) |
| **Software development** | File containers, volume backend, mounting and unmounting, backup and recovery, CLI, future GUI, and software tests. | [Software prompt in German](../de/Fully-Encrypted-Initialisierungsprompt-Software.de.md) |
| **Hardware development** | Red Box architecture, hardware and firmware candidates, protected input and output, offline pairing, sensors, vendor inquiries, and lab acceptance. | [Hardware prompt in German](../de/Fully-Encrypted-Initialisierungsprompt-Hardware.de.md) |

**When topics overlap**, the development chat provides the verified finding and explains the implications of the options. The strategy chat decides how the issue affects product commitments and priorities. The relevant development chat receives a bounded implementation assignment.

**Current dependency.** The first software container is independent of Red Box. Outstanding biometric evidence affects sensor qualification. The minimal pairing PoC without a sensor has its own prerequisites. [Open vendor evidence](./Fully-Encrypted-Red-Box-Open-Vendor-Evidence.en.md) · [Pairing PoC](./Fully-Encrypted-Red-Box-Offline-Pairing-PoC.en.md)
