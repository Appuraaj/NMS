#!/usr/bin/env python3
"""
NETCONF Client for Open5GS 5G Core Configuration
This script provides NETCONF operations to manage 5G core network configuration
using the open5gs-config YANG model.
"""

from ncclient import manager
import xml.dom.minidom
import sys
import argparse
import yaml

# NETCONF server connection details
NETCONF_HOST = "localhost"
NETCONF_PORT = 830
NETCONF_USER = "admin"
NETCONF_PASS = "admin"

# YANG namespace
YANG_NS = "urn:ietf:params:xml:ns:yang:open5gs-config"


class Open5GSNETCONFClient:
    """NETCONF client for Open5GS configuration management"""

    def __init__(self, host=NETCONF_HOST, port=NETCONF_PORT, username=NETCONF_USER, password=NETCONF_PASS):
        self.host = host
        self.port = port
        self.username = username
        self.password = password
        self.conn = None

    def connect(self):
        """Establish NETCONF connection"""
        try:
            self.conn = manager.connect(
                host=self.host,
                port=self.port,
                username=self.username,
                password=self.password,
                hostkey_verify=False,
                device_params={'name': 'default'},
                allow_agent=False,
                look_for_keys=False
            )
            print(f"✓ Connected to NETCONF server at {self.host}:{self.port}")
            return True
        except Exception as e:
            print(f"✗ Failed to connect to NETCONF server: {e}")
            return False

    def disconnect(self):
        """Close NETCONF connection"""
        if self.conn:
            self.conn.close_session()
            print("✓ NETCONF connection closed")

    def get_capabilities(self):
        """Retrieve server capabilities"""
        if not self.conn:
            print("✗ Not connected to server")
            return

        print("\n=== Server Capabilities ===")
        for capability in self.conn.server_capabilities:
            print(f"  - {capability}")

    def add_subscriber(self, imsi, msisdn=None, opc=None, key=None, apn="internet", 
                      ambr_uplink=1000000000, ambr_downlink=2000000000):
        """Add a new subscriber via NETCONF"""
        config_xml = f"""
        <config xmlns="urn:ietf:params:xml:ns:netconf:base:1.0">
            <subscribers xmlns="{YANG_NS}">
                <subscriber>
                    <imsi>{imsi}</imsi>
                    {f'<msisdn>{msisdn}</msisdn>' if msisdn else ''}
                    {f'<opc>{opc}</opc>' if opc else ''}
                    {f'<key>{key}</key>' if key else ''}
                    <apn>{apn}</apn>
                    <ambr-uplink>{ambr_uplink}</ambr-uplink>
                    <ambr-downlink>{ambr_downlink}</ambr-downlink>
                    <slice-sst>1</slice-sst>
                    <slice-sd>000001</slice-sd>
                    <default-session-type>IPv4</default-session-type>
                    <qos-profile>9</qos-profile>
                    <session-ambr-uplink>{ambr_uplink}</session-ambr-uplink>
                    <session-ambr-downlink>{ambr_downlink}</session-ambr-downlink>
                </subscriber>
            </subscribers>
        </config>
        """
        
        try:
            self.conn.edit_config(target='running', config=config_xml)
            print(f"✓ Subscriber {imsi} added successfully")
            return True
        except Exception as e:
            print(f"✗ Failed to add subscriber: {e}")
            return False

    def modify_subscriber(self, imsi, **kwargs):
        """Modify subscriber configuration"""
        updates = ""
        for key, value in kwargs.items():
            key_name = key.replace('_', '-')
            updates += f"<{key_name}>{value}</{key_name}>\n                    "
        
        config_xml = f"""
        <config xmlns="urn:ietf:params:xml:ns:netconf:base:1.0">
            <subscribers xmlns="{YANG_NS}">
                <subscriber>
                    <imsi>{imsi}</imsi>
                    {updates}
                </subscriber>
            </subscribers>
        </config>
        """
        
        try:
            self.conn.edit_config(target='running', config=config_xml)
            print(f"✓ Subscriber {imsi} modified successfully")
            return True
        except Exception as e:
            print(f"✗ Failed to modify subscriber: {e}")
            return False

    def delete_subscriber(self, imsi):
        """Delete a subscriber"""
        config_xml = f"""
        <config xmlns="urn:ietf:params:xml:ns:netconf:base:1.0">
            <subscribers xmlns="{YANG_NS}" operation="delete">
                <subscriber>
                    <imsi>{imsi}</imsi>
                </subscriber>
            </subscribers>
        </config>
        """
        
        try:
            self.conn.edit_config(target='running', config=config_xml)
            print(f"✓ Subscriber {imsi} deleted successfully")
            return True
        except Exception as e:
            print(f"✗ Failed to delete subscriber: {e}")
            return False

    def get_subscribers(self):
        """Retrieve all subscribers"""
        filter_xml = f"""
        <filter>
            <subscribers xmlns="{YANG_NS}"/>
        </filter>
        """
        
        try:
            result = self.conn.get_config(source='running', filter=filter_xml)
            print("\n=== Subscribers ===")
            print(xml.dom.minidom.parseString(str(result)).toprettyxml())
            return result
        except Exception as e:
            print(f"✗ Failed to get subscribers: {e}")
            return None

    def modify_amf_config(self, **kwargs):
        """Modify AMF configuration"""
        updates = ""
        for key, value in kwargs.items():
            key_name = key.replace('_', '-')
            updates += f"<{key_name}>{value}</{key_name}>\n                "
        
        config_xml = f"""
        <config xmlns="urn:ietf:params:xml:ns:netconf:base:1.0">
            <amf xmlns="{YANG_NS}">
                {updates}
            </amf>
        </config>
        """
        
        try:
            self.conn.edit_config(target='running', config=config_xml)
            print("✓ AMF configuration modified successfully")
            return True
        except Exception as e:
            print(f"✗ Failed to modify AMF config: {e}")
            return False

    def modify_smf_config(self, **kwargs):
        """Modify SMF configuration"""
        updates = ""
        for key, value in kwargs.items():
            key_name = key.replace('_', '-')
            updates += f"<{key_name}>{value}</{key_name}>\n                "
        
        config_xml = f"""
        <config xmlns="urn:ietf:params:xml:ns:netconf:base:1.0">
            <smf xmlns="{YANG_NS}">
                {updates}
            </smf>
        </config>
        """
        
        try:
            self.conn.edit_config(target='running', config=config_xml)
            print("✓ SMF configuration modified successfully")
            return True
        except Exception as e:
            print(f"✗ Failed to modify SMF config: {e}")
            return False

    def get_config(self, xpath=None):
        """Get configuration using XPath filter"""
        if xpath:
            filter_xml = f'<filter type="xpath" select="{xpath}"/>'
        else:
            filter_xml = '<filter/>'
        
        try:
            result = self.conn.get_config(source='running', filter=filter_xml)
            print("\n=== Configuration ===")
            print(xml.dom.minidom.parseString(str(result)).toprettyxml())
            return result
        except Exception as e:
            print(f"✗ Failed to get config: {e}")
            return None


def main():
    parser = argparse.ArgumentParser(description='Open5GS NETCONF Client')
    parser.add_argument('--host', default=NETCONF_HOST, help='NETCONF server host')
    parser.add_argument('--port', type=int, default=NETCONF_PORT, help='NETCONF server port')
    parser.add_argument('--user', default=NETCONF_USER, help='NETCONF username')
    parser.add_argument('--password', default=NETCONF_PASS, help='NETCONF password')
    
    subparsers = parser.add_subparsers(dest='command', help='Command to execute')
    
    # Add subscriber
    add_sub = subparsers.add_parser('add-subscriber', help='Add a subscriber')
    add_sub.add_argument('--imsi', required=True, help='IMSI (15 digits)')
    add_sub.add_argument('--msisdn', help='MSISDN')
    add_sub.add_argument('--key', help='Authentication key')
    add_sub.add_argument('--opc', help='OPC key')
    add_sub.add_argument('--apn', default='internet', help='APN')
    
    # Modify subscriber
    mod_sub = subparsers.add_parser('modify-subscriber', help='Modify subscriber')
    mod_sub.add_argument('--imsi', required=True, help='IMSI')
    mod_sub.add_argument('--msisdn', help='MSISDN')
    mod_sub.add_argument('--apn', help='APN')
    mod_sub.add_argument('--ambr-uplink', type=int, help='AMBR uplink (bps)')
    mod_sub.add_argument('--ambr-downlink', type=int, help='AMBR downlink (bps)')
    
    # Delete subscriber
    del_sub = subparsers.add_parser('delete-subscriber', help='Delete subscriber')
    del_sub.add_argument('--imsi', required=True, help='IMSI')
    
    # Get subscribers
    subparsers.add_parser('get-subscribers', help='Get all subscribers')
    
    # Modify AMF
    mod_amf = subparsers.add_parser('modify-amf', help='Modify AMF config')
    mod_amf.add_argument('--max-ues', type=int, help='Max UEs')
    mod_amf.add_argument('--ngap-port', type=int, help='NGAP port')
    
    # Modify SMF
    mod_smf = subparsers.add_parser('modify-smf', help='Modify SMF config')
    mod_smf.add_argument('--session-max', type=int, help='Max sessions')
    mod_smf.add_argument('--dns-primary', help='Primary DNS')
    
    # Get config
    get_cfg = subparsers.add_parser('get-config', help='Get configuration')
    get_cfg.add_argument('--xpath', help='XPath filter')
    
    # Capabilities
    subparsers.add_parser('capabilities', help='Show server capabilities')
    
    args = parser.parse_args()
    
    if not args.command:
        parser.print_help()
        return
    
    # Create client and connect
    client = Open5GSNETCONFClient(host=args.host, port=args.port, 
                                  username=args.user, password=args.password)
    
    if not client.connect():
        sys.exit(1)
    
    try:
        # Execute command
        if args.command == 'add-subscriber':
            client.add_subscriber(
                imsi=args.imsi,
                msisdn=args.msisdn,
                key=args.key,
                opc=args.opc,
                apn=args.apn
            )
        elif args.command == 'modify-subscriber':
            kwargs = {}
            if args.msisdn:
                kwargs['msisdn'] = args.msisdn
            if args.apn:
                kwargs['apn'] = args.apn
            if args.ambr_uplink:
                kwargs['ambr_uplink'] = args.ambr_uplink
            if args.ambr_downlink:
                kwargs['ambr_downlink'] = args.ambr_downlink
            client.modify_subscriber(args.imsi, **kwargs)
        elif args.command == 'delete-subscriber':
            client.delete_subscriber(args.imsi)
        elif args.command == 'get-subscribers':
            client.get_subscribers()
        elif args.command == 'modify-amf':
            kwargs = {}
            if args.max_ues:
                kwargs['max_ues'] = args.max_ues
            if args.ngap_port:
                kwargs['ngap_port'] = args.ngap_port
            client.modify_amf_config(**kwargs)
        elif args.command == 'modify-smf':
            kwargs = {}
            if args.session_max:
                kwargs['session_max'] = args.session_max
            if args.dns_primary:
                kwargs['dns_ipv4_primary'] = args.dns_primary
            client.modify_smf_config(**kwargs)
        elif args.command == 'get-config':
            client.get_config(xpath=args.xpath)
        elif args.command == 'capabilities':
            client.get_capabilities()
    finally:
        client.disconnect()


if __name__ == '__main__':
    main()




