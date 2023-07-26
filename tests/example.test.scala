//> using test.dep org.scalameta::munit::0.7.29
//> using test.dep com.lihaoyi::requests::0.8.0
//> using test.dep com.lihaoyi::upickle::3.1.2

import requests._

import java.io.IOException
import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.Paths
import scala.concurrent.Await
import scala.concurrent.ExecutionContext
import scala.concurrent.Future
import scala.concurrent.duration.DurationInt
import scala.jdk.StreamConverters.*

class Example extends munit.FunSuite:

  val host = "http://localhost:8080"

  given ExecutionContext = ExecutionContext.global

  def goParentUntil(dir: String): Path =
    def go(current: Path): Path =
      if current.getFileName.toString == dir then current
      else go(current.getParent)

    go(Paths.get(".").toAbsolutePath)

  def loadResource(resourceType: String, path: Path): Future[Unit] = Future {
    val r = post(
      url = s"${host}/matchboxv3/fhir/${resourceType}",
      headers = Map(
        "Accept" -> "application/fhir+json;fhirVersion=4.0",
        "Content-Type" -> "application/fhir+json;fhirVersion=4.0"
      ),
      data = path
    )
    if !r.is2xx then throw IOException(s"Counldn't create resource $path")
  }

  def loadMapping(path: Path): Future[Unit] = Future {
    val r = post(
      url = s"${host}/matchboxv3/fhir/StructureMap",
      headers = Map(
        "Accept" -> "application/fhir+xml;fhirVersion=4.0",
        "Content-Type" -> "text/fhir-mapping"
      ),
      data = path
    )
    if !r.is2xx then throw IOException(s"Counldn't create resource $path")
  }

  override def beforeAll(): Unit =
    val resourcesPath = goParentUntil("ahdb-mapping-service")
      .resolve("resources")
      .resolve("fhir")
    val mappingsPath = goParentUntil("ahdb-mapping-service")
      .resolve("resources")
      .resolve("mappings")
    val uploadResources = Files
      .list(resourcesPath)
      .toScala(LazyList)
      .flatMap { x =>
        Files.list(x).toScala(LazyList).map(x.getFileName.toString -> _)
      }
      .map(loadResource.tupled)
    val mappings = Files
      .list(mappingsPath)
      .toScala(LazyList)
      .map(loadMapping)
    Await.ready(
      Future.sequence(uploadResources ++ mappings),
      atMost = 5.seconds
    )

  test("$transform motu-hospital-stay.json") {
    val r = post(
      url =
        s"${host}/matchboxv3/fhir/StructureMap/$$transform?source=http://ahdbservices.it/fhir/StructureMap/MotuHospitalStayToBundle",
      headers = Map(
        "Accept" -> "application/fhir+json;fhirVersion=4.0",
        "Content-Type" -> "application/fhir+json;fhirVersion=4.0"
      ),
      data = goParentUntil("ahdb-mapping-service")
        .resolve("resources")
        .resolve("sources")
        .resolve("motu-hospital-stay.json")
    )
    val data = ujson.read(r.text())
    val resources = data("entry").arr.map(_.obj("resource"))
    assert(r.statusCode == 200)
    assert(
      resources
        .filter(e =>
          e.obj("resourceType").str == "QuestionnaireResponse" && e
            .obj("questionnaire")
            .str == "http://ahdbservices.it/fhir/Questionnaire/Barthel"
        )
        .size == 3
    )
    assert(
      resources
        .filter(e =>
          e.obj("resourceType").str == "QuestionnaireResponse" && e
            .obj("questionnaire")
            .str == "http://ahdbservices.it/fhir/Questionnaire/RERMultif"
        )
        .size == 2
    )
    assert(
      resources
        .filter(e =>
          e.obj("resourceType").str == "QuestionnaireResponse" && e
            .obj("questionnaire")
            .str == "http://ahdbservices.it/fhir/Questionnaire/Morse"
        )
        .size == 3
    )
    assert(
      resources
        .filter(e =>
          e.obj("resourceType").str == "QuestionnaireResponse" && e
            .obj("questionnaire")
            .str == "http://ahdbservices.it/fhir/Questionnaire/AMP"
        )
        .size == 2
    )
    assert(
      resources
        .filter(e =>
          e.obj("resourceType").str == "QuestionnaireResponse" && e
            .obj("questionnaire")
            .str == "http://ahdbservices.it/fhir/Questionnaire/LCI"
        )
        .size == 2
    )
  }

  test("$transform motu-patient.json") {
    val r = post(
      url =
        s"${host}/matchboxv3/fhir/StructureMap/$$transform?source=http://ahdbservices.it/fhir/StructureMap/MotuPatientToBundle",
      headers = Map(
        "Accept" -> "application/fhir+json;fhirVersion=4.0",
        "Content-Type" -> "application/fhir+json;fhirVersion=4.0"
      ),
      data = goParentUntil("ahdb-mapping-service")
        .resolve("resources")
        .resolve("sources")
        .resolve("motu-patient.json")
    )
    val data = ujson.read(r.text())
    assert(r.statusCode == 200)
    assert(data("resourceType").str == "Bundle")
    assert(data("type").str == "transaction")
    assert(
      data("entry")
        .arr(0)
        .obj("resource")
        .obj("identifier")
        .arr(0)
        .obj("value")
        .str == "XXYYZZ"
    )
    assert(data("entry").arr(0).obj("resource").obj("gender").str == "male")
    assert(
      data("entry").arr(0).obj("resource").obj("birthDate").str == "1970-01-01"
    )
  }
