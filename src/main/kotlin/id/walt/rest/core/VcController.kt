package id.walt.rest.core

import id.walt.common.KlaxonWithConverters
import id.walt.credentials.w3c.toPresentableCredential
import id.walt.credentials.w3c.VerifiableCredential
import id.walt.sdjwt.SDMapBuilder
import id.walt.services.vc.JsonLdCredentialService
import id.walt.signatory.ProofConfig
import io.javalin.http.BadRequestResponse
import io.javalin.http.ContentType
import io.javalin.http.Context
import io.javalin.plugin.openapi.dsl.document
import kotlinx.serialization.Serializable

@Serializable
data class CreateVcRequest(
    val issuerDid: String,
    val subjectDid: String?,
    val credentialOffer: String?,
    val templateId: String? = null,
    val domain: String? = null,
    val nonce: String? = null,
)

@Serializable
data class PresentVcRequest(
    val vc: String,
    val holderDid: String,
    val domain: String?,
    val challenge: String?
)

data class SignVCRequest(
    val vc: String,
    val config: ProofConfig
)

@Serializable
data class VerifyVcRequest(
    val vcOrVp: String
)

object VcController {

    private val credentialService = JsonLdCredentialService.getService()

    fun load(ctx: Context) {
        ctx.json("todo - load")
    }

    fun loadDocs() = document().operation {
        it.summary("Load VC").operationId("loadVc").addTagsItem("Verifiable Credentials")
    }.body<String> { it.description("ID of the DID to be loaded") }.json<String>("200")

    fun delete(ctx: Context) {
        ctx.json("todo - delete")
    }

    fun deleteDocs() = document().operation {
        it.summary("Delete VC").operationId("deleteVc").addTagsItem("Verifiable Credentials")
    }.body<String> { it.description("ID of VC to be deleted") }.json<String>("200")

    fun create(ctx: Context) {
        val createVcReq = ctx.bodyAsClass(CreateVcRequest::class.java)
        ctx.contentType(ContentType.JSON).result(
            credentialService.sign(
                createVcReq.credentialOffer!!,
                ProofConfig(
                    issuerDid = createVcReq.issuerDid,
                    domain = createVcReq.domain,
                    nonce = createVcReq.nonce
                )
            )
        )
    }

    fun createDocs() = document().operation {
        it.summary("Create VC").operationId("createVc").addTagsItem("Verifiable Credentials")
    }
        .body<CreateVcRequest> { it.description("Create a W3C Verifiable Credential by providing the full credential content (credentialOffer).") }
        .json<String>("200") { it.description("The signed credential") }

    fun present(ctx: Context) {
        val presentVcReq = ctx.bodyAsClass(PresentVcRequest::class.java)
        ctx.result(
            credentialService.present(
                listOf(presentVcReq.vc.toPresentableCredential()),
                presentVcReq.holderDid,
                presentVcReq.domain,
                presentVcReq.challenge,
                null
            )
        )
    }

    fun presentDocs() = document().operation {
        it.summary("Present VC").operationId("presentVc").addTagsItem("Verifiable Credentials")
    }.body<PresentVcRequest> { it.description("Defines the VC to be presented") }
        .json<String>("200") { it.description("The signed presentation") }

    fun sign(ctx: Context) {
        val req = KlaxonWithConverters().parse<SignVCRequest>(ctx.body()) ?: throw BadRequestResponse("Cannot parse SignVCRequest body")
        val credential = VerifiableCredential.fromJson(req.vc)
        if ("VerifiableCredential" !in credential.type || "verifiableCredential" in credential.properties) {
            throw BadRequestResponse("The credential supplied must be a Verifiable Crdential.")
        }

        ctx.result(
            credentialService.sign(credential.toString(), req.config)
        )
    }

    fun signDocs() = document().operation {
        it.summary("Sign VC").operationId("signVc").addTagsItem("Verifiable Credentials").description(
            "This call creates a W3C Verifiable Credential. Note that the <b>issuerDid</b>, and the <b>subjectDid</b>, are mandatory parameters. All other parameters are optional. <br><br> This is a example request, that also demonstrates how to populate the credential with custom data: the <br><br>{<br>" + "  \"config\": {<br>" + " &nbsp;&nbsp;&nbsp;&nbsp;   \"issuerDid\": \"did:ebsi:zuathxHtXTV8psijTjtuZD7\",<br>" + " &nbsp;&nbsp;&nbsp;&nbsp;   \"subjectDid\": \"did:key:z6MkwfgBDSMRqXaJtw5DjhkJdDsDmRNSrvrM1L6UMBDtvaSX\",<br>" + " &nbsp;&nbsp;&nbsp;&nbsp; \"selectiveDisclosure\": \n" +
                    SDMapBuilder().addField("credentialSubject", false, SDMapBuilder().addField("firstName", true).build()).build().toJSON().toString() + "\n" +
                    "<br>},<br>" + "  \"credentialData\": {<br>" + " &nbsp;&nbsp;&nbsp;&nbsp;   \"credentialSubject\": {<br>" + " &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;     \"firstName\": \"Severin\"<br>" + " &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;   }<br>" + " &nbsp;&nbsp;&nbsp;&nbsp; }<br>" + "}<br>"
        )
    }.body<String>()
    { it.description("SignVCRequest: vc: String, config: ProofConfig") }.json<String>("200")

    fun verify(ctx: Context) {
        val verifyVcReq = ctx.bodyAsClass(VerifyVcRequest::class.java)
        ctx.json(credentialService.verify(verifyVcReq.vcOrVp))
    }

    fun verifyDocs() = document().operation {
        it.summary("Verify VC").operationId("verifyVc").addTagsItem("Verifiable Credentials")
    }.body<VerifyVcRequest> { it.description("VC to be verified") }
        .json<VerifyVcRequest>("200") { it.description("Verification result object") }

    fun list(ctx: Context) {
        ctx.json(credentialService.listVCs())
    }

    fun listDocs() = document().operation {
        it.summary("List VCs").operationId("listVcs").addTagsItem("Verifiable Credentials")
    }.json<Array<String>>("200")

    fun import(ctx: Context) {
        ctx.json("todo - import")
    }

    fun importDocs() = document().operation {
        it.summary("Import VC").operationId("importVc").addTagsItem("Verifiable Credentials")
    }.body<String>().json<String>("200")

}
