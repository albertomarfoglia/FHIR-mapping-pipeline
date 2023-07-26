//> using test.dep org.scalameta::munit::0.7.29
//> using test.dep com.lihaoyi::requests::0.8.0
//> using test.dep com.lihaoyi::upickle::3.1.2

import requests._
import java.nio.file.Paths
import java.nio.file.Path
import java.nio.file.Files

import scala.jdk.StreamConverters.*
import scala.concurrent.Future
import scala.concurrent.ExecutionContext
import scala.concurrent.Await
import scala.concurrent.duration.DurationInt
import java.io.IOException

class Example extends munit.FunSuite:

  val host = "http://localhost:8080"

  given ExecutionContext = ExecutionContext.global

  def goParentUntil(dir: String): Path = 
    def go(current: Path): Path = 
      if current.getFileName.toString == dir then current
      else go(current.getParent)

    go(Paths.get(".").toAbsolutePath)
    
  def loadResource(resourceType: String, path: Path): Future[Unit] =
    Future {
      val r = post(
        url = s"${host}/matchboxv3/fhir/${resourceType}",
        headers = Map(
          "Accept" -> "application/fhir+json;fhirVersion=4.0",
          "Content-Type" -> "application/fhir+json;fhirVersion=4.0",
        ),
        data = path
      )

      if !r.is2xx then throw IOException(s"Counldn't create resource $path")
    }
  

  override def beforeAll(): Unit = 
    val resourcesPath = goParentUntil("ahdb-mapping-service")
      .resolve("resources")
      .resolve("fhir")
    val uploadResources = Files.list(resourcesPath)
      .toScala(LazyList)
      .flatMap { x => Files.list(x).toScala(LazyList).map(x.getFileName.toString -> _) }
      .map(loadResource.tupled)
    Await.ready(Future.sequence(uploadResources), atMost = 5.seconds)

  test("POST StructureDefinition") {
    val r = post(
      url = s"${host}/matchboxv3/fhir/StructureDefinition",
      headers = Map(
        "Accept" -> "application/fhir+json;fhirVersion=4.0",
        "Content-Type" -> "application/fhir+json;fhirVersion=4.0",
      ),
      data = new java.io.File("resources/fhir/StructureDefinition/LCI.json")
    )

    assert(r.statusCode == 201)
  }

  test("example") {
    assert(1 == 1)
  }