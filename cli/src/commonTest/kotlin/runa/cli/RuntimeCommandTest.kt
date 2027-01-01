package runa.cli

import runa.engine.Engine
import runa.engine.EngineInfo
import runa.engine.testing.FakeEngine
import runa.platform.Cpu
import runa.platform.Gpu
import runa.platform.GpuSource
import runa.platform.HardwareSurvey
import runa.platform.HostOs
import runa.testing.assertGolden
import kotlin.test.Test
import kotlin.test.assertEquals

class RuntimeCommandTest {
    private val cli = TestCli()

    @Test
    fun lsListsTheBackendsOfTheEngine() {
        val built = engineOf("cpu", "mtl", "blas", gpuOffload = true)

        assertEquals(
            """
            BACKEND  ENGINE     VERSION
            cpu      llama.cpp  b6100
            mtl      llama.cpp  b6100
            blas     llama.cpp  b6100

            """.trimIndent(),
            cli
                .run("runtime", "ls", engine = built)
                .stdout
                .lines()
                .joinToString("\n") { it.trimEnd() },
        )
        assertEquals(
            """[{"name":"llama.cpp","version":"b6100","accelerators":["cpu","mtl","blas"],"gpu_offload":true}]""" + "\n",
            cli.run("runtime", "ls", "--json", engine = built).stdout,
        )
    }

    /** What the build has does not depend on the machine: no GPU is asked for, and no daemon. */
    @Test
    fun lsSaysNothingAboutTheMachine() {
        val run = cli.run("runtime", "ls", engine = engineOf("cpu", "cuda", gpuOffload = false))

        assertEquals(0, run.exitCode)
        assertEquals(
            listOf("BACKEND", "cpu", "cuda"),
            run.stdout
                .trim()
                .lines()
                .map { it.substringBefore(' ') },
        )
        assertEquals("", run.stderr)
    }

    @Test
    fun lsIsRefusedForLmStudio() {
        val run = cli.run("--backend", "lmstudio", "runtime", "ls")

        assertEquals(cli.run("--backend", "lmstudio", "runtime", "survey").exitCode, run.exitCode)
        assertEquals("", run.stdout)
        assertEquals(2, run.exitCode, run.stderr)
    }

    @Test
    fun surveyShowsTheMachineAndTheEngine() {
        val run = cli.run("runtime", "survey")

        assertEquals(0, run.exitCode)
        assertGolden("runtime-survey.txt", run.stdout)
        assertGolden("runtime-survey.json", cli.run("runtime", "survey", "--json").stdout)
        assertEquals("", run.stderr)
    }

    @Test
    fun surveySaysWhatTheSystemDidNotTell() {
        val bare =
            HardwareSurvey(
                HostOs.LINUX,
                Cpu(model = null, "arm64", cores = null, performanceCores = null, threads = 4),
                memoryBytes = null,
                gpus = emptyList(),
            )

        assertEquals(
            """
            CPU: arm64, 4 threads
            Memory: unknown
            GPU: none found
            Engine: fake 0 (cpu)

            """.trimIndent(),
            cli.run("runtime", "survey", hardware = bare).stdout,
        )
        assertEquals(
            """{"os":"linux","cpu":{"model":null,"architecture":"arm64","cores":null,"performance_cores":null,"threads":4},""" +
                """"memory_bytes":null,"gpus":[],"engine":{"name":"fake","version":"0","accelerators":["cpu"],"gpu_offload":false}}""" +
                "\n",
            cli.run("runtime", "survey", "--json", hardware = bare).stdout,
        )
    }

    @Test
    fun surveySaysWhenTheGpusAreNotUsed() {
        val linux =
            HardwareSurvey(
                os = HostOs.LINUX,
                cpu = Cpu("AMD Ryzen 9 7950X 16-Core Processor", "x86_64", cores = 16, performanceCores = null, threads = 32),
                memoryBytes = 64_000_000_000,
                gpus =
                    listOf(
                        Gpu("NVIDIA GeForce RTX 4090", 24_000_000_000, unifiedMemory = false, GpuSource.NVIDIA_SMI),
                        Gpu("Intel GPU (8086:9a49)", null, unifiedMemory = false, GpuSource.SYSFS),
                    ),
            )

        assertEquals(
            """
            CPU: AMD Ryzen 9 7950X 16-Core Processor (x86_64), 16 cores, 32 threads
            Memory: 64.0 GB
            GPU: NVIDIA GeForce RTX 4090, 24.0 GB (nvidia-smi)
            GPU: Intel GPU (8086:9a49) (sysfs)
            Engine: fake 0 (cpu)
            This build of runa computes on the CPU only

            """.trimIndent(),
            cli.run("runtime", "survey", hardware = linux).stdout,
        )
    }

    @Test
    fun runtimeAloneAndHelpExplainTheCommand() {
        assertEquals(cli.run("runtime", "--help").stdout, cli.run("runtime").stdout)
        assertGolden("runtime-help.txt", cli.run("runtime", "--help").stdout)
        assertGolden("runtime-ls-help.txt", cli.run("runtime", "ls", "--help").stdout)
        assertGolden("runtime-survey-help.txt", cli.run("runtime", "survey", "--help").stdout)
    }

    private fun engineOf(
        vararg accelerators: String,
        gpuOffload: Boolean,
    ): Engine =
        object : Engine by FakeEngine() {
            override val info = EngineInfo("llama.cpp", "b6100", accelerators.toList(), gpuOffload)
        }
}
