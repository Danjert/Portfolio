# Disclaimer

## Purpose
This portfolio documents personal cybersecurity projects built for learning and demonstrating security operations, detection engineering, vulnerability assessment, and incident reporting skills. It includes an enterprise SOC home lab, Capture The Flag (CTF) and training walkthroughs (such as TryHackMe), technical security assessment reports, and research projects. All materials are provided for **educational and portfolio purposes only**.

## Authorized & Lab-Only Use
- All home lab infrastructure (firewalls, SIEM, EDR, endpoints, attacker and target VMs) operates inside an isolated, self-owned virtual environment.
- All offensive walkthroughs, vulnerability assessments, and adversary simulations (including Atomic Red Team, Kali Linux, Metasploitable, and TryHackMe rooms) were performed exclusively within authorized, intentionally vulnerable training environments.
- Never run the techniques, scripts, or tools documented here against systems, networks, or accounts that you do not own or have explicit written authorization to test. Unauthorized access or testing is illegal, and you are solely responsible for complying with all applicable laws and policies.

## Not Production Guidance
The configurations, detection rules, and remediation recommendations across these projects are built for lab and training environments. They prioritize learning and visibility over production requirements such as high availability, hardened credentials, retention, scaling, and change control. Do not deploy any configuration or rule into production without independent review, testing, and adaptation to your environment. Detection rules and exclusions were tuned for small lab workloads and may generate false positives or miss activity elsewhere.

## CTF Walkthroughs & Assessment Reports
Security assessment reports and walkthroughs (such as TryHackMe write-ups) reflect point-in-time testing against intentionally vulnerable lab targets. Severity ratings (e.g., CVSS v3.1) and remediation plans model potential real-world impact for reporting practice and do not represent live production audits. Flags, challenge answers, and sensitive artifacts are redacted or omitted where required to respect platform guidelines and preserve learning value for others.

## No Warranty and Limitation of Liability
All content across current and future projects in this repository is provided "as is", without warranty of any kind, and may contain errors or become outdated as software evolves. To the maximum extent permitted by law, the author is not liable for any damage, data loss, security incident, or other consequence arising from the use of this material. See the [LICENSE](./LICENSE) file for full terms.

## No Professional Advice
Nothing in this portfolio constitutes legal, compliance, or professional security consulting advice.

## Third-Party Software, Platforms, Rulesets, and Trademarks
Projects in this portfolio reference or utilize third-party software, platforms, and rulesets, including Splunk Enterprise (and its apps/add-ons), Wazuh, OPNsense, Suricata, Emerging Threats rulesets, Sysmon, SwiftOnSecurity Sysmon configuration, Atomic Red Team, TryHackMe, Windows, Ubuntu, and Kali Linux. All product names, platform names, logos, and trademarks belong to their respective owners and are used strictly for identification. This portfolio is **not affiliated with, sponsored by, or endorsed by** any of them.

Each third-party tool, platform, or ruleset remains subject to its own license and terms of service, which you must review and follow separately. The MIT License in this repository covers only the original documentation, diagrams, notes, and configuration text written by the author. It does not grant any rights to third-party software or content.

## Data and Privacy
IP addresses, hostnames, and usernames shown in lab documentation originate from isolated virtual networks. Screenshots, logs, and command outputs are reviewed to remove credentials, tokens, flags, email addresses, and personal data prior to publication. If you identify any sensitive information in this repository, please open an issue or contact the author for immediate removal.

## Views
The views, analyses, and work presented in this portfolio are the author's own and do not represent those of any current or former employer or organization.

---

For an overview of the projects and structure in this portfolio, see the main [README.md](./README.md).