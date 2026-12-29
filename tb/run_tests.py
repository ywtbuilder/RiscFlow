"""Run the SoC smoke test, pipeline checks and bundled RV32IM images."""

from pathlib import Path
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]


def run(*command):
    subprocess.run(command, cwd=ROOT, check=True)


def main():
    sources = [
        *sorted((ROOT / "rtl").glob("*.v")),
        *sorted((ROOT / "TestCpu.srcs/sources_1/new").glob("*.v")),
        "tb/open_risc_v_soc2.v",
        "tb/tb.v",
    ]
    images = sorted((ROOT / "inst_txt").glob("rv32u*-p-*.txt"))
    if not images:
        raise SystemExit("No test images found")

    with tempfile.TemporaryDirectory() as tmp:
        sim = Path(tmp) / "tb.vvp"
        run("iverilog", "-g2012", "-Irtl", "-s", "tb", "-o", sim, *sources)
        run("vvp", sim)
        run("vvp", sim, "+directed")
        passed = 0
        for image in images:
            if image.name == "rv32ui-p-fence_i.txt":
                print(f"SKIP {image.name} (separate instruction ROM and data RAM)", flush=True)
                continue
            run("vvp", sim, f"+image=inst_txt/{image.name}")
            passed += 1
        print(f"{passed}/{len(images)} images passed, {len(images) - passed} skipped")


if __name__ == "__main__":
    try:
        main()
    except FileNotFoundError as error:
        raise SystemExit(f"Missing {error.filename}. Install Icarus Verilog and check PATH.")
    except subprocess.CalledProcessError as error:
        raise SystemExit(error.returncode)
