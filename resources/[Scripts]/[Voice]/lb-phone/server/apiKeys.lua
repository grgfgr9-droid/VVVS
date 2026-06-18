-- Webhook for instapic posts, recommended to be a public channel
INSTAPIC_WEBHOOK = "https://discord.com/api/webhooks/"
-- Webhook for birdy posts, recommended to be a public channel
BIRDY_WEBHOOK = "https://discord.com/api/webhooks/"

-- Discord webhook or API key for server logs
-- We recommend https://fivemanage.com/ for logs. Use code "LBLOGS" for 20% off the Logs Pro plan
LOGS = {
    Default = "https://discord.com/api/webhooks/1442561470368972925/AJVuYe_ViMuqYbBOjYi9N3620hitvbB_EecRMFVY6ATyJxK0YWcFtF41wn7cxfB-LgfW", -- set to false to disable
    Calls = "https://discord.com/api/webhooks/1442560275336134748/V_TewlcDMsz-_zY46CZRKgnvZaytNC_XuNtj1AZd3BZySmzsZ5o0bZwckRNeEliQMrKE",
    Messages = "https://discord.com/api/webhooks/1442560433151148214/g4998krvDj9PypMNM57sb7u5YNBNHVL7DeugaJKGyAYhIaSa_G0nrIhsxMEkdY8sQGdl",
    InstaPic = "https://discord.com/api/webhooks/1442560580425879712/u06k49PWQAfHzsi4OVMyEccfQSVXH_WTNJF3Oj7823B_6LD_hCmRrU8BmKQHBS7bZjx4",
    Birdy = "https://discord.com/api/webhooks/1442560713238511710/espMHRXH5DqFUgTa9dbqMocwWDEnX4SqmqpSLhqwPNLTAG8064chPeLrkelvg64-Q9uR",
    YellowPages = "https://discord.com/api/webhooks/1442560796130410496/tSm9OvmAQPBGpU1GDQOHODHKRPSalM9HORVQUEB1L4DE_y4BXE2Ls9zEGj0kRBxjgfX1",
    Marketplace = "https://discord.com/api/webhooks/1442560875537109004/Pa8G1d2oznvCEjUajIuZ48eaT1k8yCa3itjozw_jvrcPlKgWs7soRfWQtY1eoKKAJoxI",
    Mail = "https://discord.com/api/webhooks/1442560945716203610/rYZ55wXKi7B5_GuIIlZZK5BLgp2lprSmFehD1p5DrW-0CAw2KTG-bNhgUGbuXOPTbgBg",
    Wallet = "https://discord.com/api/webhooks/1442561018122342492/yNBpPyQ3oKSQZ0-SpcX1B8H_XmlN_TT98-sW7Us1RQkGnZcIgAu26hduVdwHoBuMBS2P",
    DarkChat = "https://discord.com/api/webhooks/1442561152218304514/uBsCzfpwRmGBi0jHVF2WyCuKSlzMyCsvUnq4MUFDL1J6CI4YbRItP-P4zzfQJLU6fgGe",
    Services = "https://discord.com/api/webhooks/1442561214965350451/nTiz1qvdX9fE5NTTcS2ZGBFdOc7zMD6Q4rsZvx-IPaWksrGeybhdPsVKMLupOBtNxbDq",
    Crypto = "https://discord.com/api/webhooks/1442561279616094281/QGYuXgtEPzV6WT3lpZk4FpfE_NP1gq0OI1w3nUrIIt3SAQCMR4Xx4b0RGSgaHcSmPgLd",
    Trendy = "https://discord.com/api/webhooks/1442561337644421182/5K77vPtxDvI1f8XlmtFmuGn3CpTnMKYaN9byDRsb4UMdyMMAy2drwLF6XubxAo2KHqan",
    Uploads = "https://discord.com/api/webhooks/1442561397765443714/c6NlVUvmr66M_wQaD0a5cavsiZ_QhVVZOHfSa-uIcIitXbFRJD8y5JALqoDm0uq6ydpf" -- all camera uploads will go here
}

DISCORD_TOKEN = nil -- you can set a discord bot token here to get the players discord avatar for logs

-- Set your API keys for uploading media here.
-- Please note that the API key needs to match the correct upload method defined in Config.UploadMethod.
-- The default upload method is Fivemanage
-- You can get your API keys from https://fivemanage.com/
-- Use code LBPHONE10 for 10% off on Fivemanage
-- A video tutorial for how to set up Fivemanage can be found here: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "RRpezV2tuByvsuX4vG3KoYEmouDGLAPk",
    Image = "mU7Lu3Kp0CAsqOkOV6Ov1npvfQLlQJWC",
    Audio = "Qaht8Ddc6n9dmvjr1X2lW91qR3xxGY9n",
}

-- Here you can set your credentials for Config.DynamicWebRTC
-- This is needed if video calls or InstaPic live streams are not working
-- You can get your credentials from https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = cde54ee55fc7d846b2e7160fd2b4b3a4,
    APIToken = ce963229a987c5d6e80fa894bc626904e136956314dfc94bdbab2db026fe5e5e,
}
