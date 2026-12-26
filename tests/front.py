"""A stand-in for the proxy of a hosting service: ends TLS, passes bytes on.
Usage: front.py CERT KEY LISTEN_IP [PORT]. Forwards to the host on 127.0.0.1:19347."""
import asyncio
import ssl
import sys


async def pump(reader, writer):
    try:
        while data := await reader.read(65536):
            writer.write(data)
            await writer.drain()
    except OSError:
        pass
    finally:
        writer.close()


async def serve(reader, writer):
    try:
        inner, outer = await asyncio.open_connection('127.0.0.1', 19347)
    except OSError:
        writer.close()
        return
    await asyncio.gather(pump(reader, outer), pump(inner, writer))


async def main():
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(sys.argv[1], sys.argv[2])
    port = int(sys.argv[4]) if len(sys.argv) > 4 else 19347
    server = await asyncio.start_server(serve, sys.argv[3], port, ssl=context)
    async with server:
        await server.serve_forever()


asyncio.run(main())
