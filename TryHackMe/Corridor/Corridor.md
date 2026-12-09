# Corridor - Web Path Enumeration & Cryptographic Hash Analysis

## Briefing

According to the OWASP Cheat Sheet Series, an Insecure Direct Object Reference (IDOR) is a vulnerability that arises when attackers can access or modify objects by manipulating identifiers used in a web application's URLs or parameters. It occurs due to missing access control checks, which fail to verify whether a user should be allowed to access specific data.

---

## Metadata & Environment
* **Target Environment:** TryHackMe Corridor Room (Lab IP: `10.67.177.23`, for this session)
* **Attacker Host:** Kali Linux (VirtualBox)
* **Tools:** OpenVPN, Firefox, Name That Hash (nth), John the Ripper and md5sum

---

## 1. Reconnaissance & Staging

### VPN Connection & Reachability
* **Objective:** Establish a secure connection to the TryHackMe private network and verify routing to the target lab machine.
* **Execution:**
  * Verified local OpenVPN installation:
    ```bash
    openvpn --version
    ```
    ![OpenVpn Version](../Assets/Corridor1.png)

  * Established the tunnel using the downloaded configuration:
    ```bash
    sudo openvpn filename.ovpn
    ```
  * Verified connectivity via ping:
    ```bash
    ping -c 3 10.67.177.23
    ```
  * **Result:** Tunnel initialized and ping responses confirmed host reachability.

---

## 2. Enumeration & Application Analysis

* **Initial Discovery:** Navigating to `http://10.67.177.23/` via Firefox reveals an interface displaying a corridor with 13 doors.

  ![Corridor Initial View](../Assets/Corridor2.png)

* **Observation:** Selecting doors routes to empty rooms, each containing a unique identifier in the URL path. Examples observed:
  * First door to the left: `http://10.67.177.23/c4ca4238a0b923820dcc509a6f75849b`
  * Middle door: `http://10.67.177.23/8f14e45fceea167a5a36dedd4bea2543`
* **Analysis:** The URL parameters resemble cryptographic hash strings rather than standard sequential integer IDs.

---

## 3. Cryptographic Analysis & Hash Identification

**Recognition:** To identify the hashing algorithm used in the URL paths, `Name That Hash` (`nth`) was run against a sample identifier:
```bash
nth -t c4ca4238a0b923820dcc509a6f75849b
```

**Finding:** `nth` identified `MD5` as the most likely algorithm for the string. This result was confirmed in the next step when John the Ripper cracked the values using `--format=raw-md5`.

**Processing:** A text file `hash.txt` was created containing the extracted hashes for each visible door.

`John the Ripper` was run against the MD5 hashes to map the strings back to their plaintext inputs:

```bash
john --format=raw-md5 hash.txt
```

**Results inspection:**

```bash
john --show --format=raw-md5 hash.txt
```

**Finding:** The hashes map directly to sequential integer values representing door numbers `1` through `13`.

![Corridor Layout](../Assets/Corridor3.png)

---

## 4. Exploitation & Flag Verification

* **Hypothesis:** Because the visible doors correspond to sequential integers (`1`-`13`), the challenge prompt ("Can you find your way back to where you came?") suggests a potential origin path (`0`) or adjacent path (`14`).
* **Payload Generation:** Computed MD5 hashes for `0` and `14` in the terminal:
  ```bash
  # Generate hash for 14
  echo -n "14" | md5sum   # aab3238922bcc25a6f606eb525ffdc56

  # Generate hash for 0
  echo -n "0" | md5sum    # cfcd208495d565ef66e7dff9f98764da
  ```

**Testing Both Paths:**

Testing path **14** (`aab3238922bcc25a6f606eb525ffdc56`) returned a not found response.

![not Found](../Assets/Corridor4.png)

Testing path **0** (`cfcd208495d565ef66e7dff9f98764da`) resolved successfully and revealed the `flag`.

![Flag](../Assets/Corridor5.png)

---

## 5. Findings Summary

| Item | Result |
| :--- | :--- |
| Identifiers are unsalted MD5 hashes of the integers `1` to `13` | Confirmed (cracked offline with John the Ripper) |
| Door `0` (`cfcd208495d565ef66e7dff9f98764da`) is reachable without a session or credentials | Confirmed; the flag was revealed |
| Door `14` (`aab3238922bcc25a6f606eb525ffdc56`) | Not found |

Impact, framework mapping and remediation are covered in the [Executive Report](./Executive_Report.md).

## 6. Scope & Limitations
* Performed only in the TryHackMe lab environment; no production systems were tested.
* Production impact is described as hypothetical in the executive report.
* The flag value is intentionally omitted from this document.